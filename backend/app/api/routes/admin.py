import html
import re
from datetime import date, datetime, timedelta, timezone
from enum import Enum

from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile, status
from pydantic import BaseModel
from sqlalchemy import case, delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import load_only, noload, selectinload

from app.core.permissions import require_permission
from app.core.security import generate_temp_password, hash_password_async
from app.db.session import get_db
from app.models.admin import AdminUser
from app.models.credential import MemberCredential
from app.models.config_list_item import ConfigListItem
from app.models.fee_settings import FeeSetting
from app.models.installment import Installment, InstallmentStatus
from app.models.member import Member, MemberStatus
from app.models.member_id_sequence import MemberIdSequence
from app.models.picnic_payment import PicnicPayment
from app.models.nominee import Nominee
from app.models.property import ApplicableDoc, CoOwner, Property
from app.models.property import ApplicableDoc, CoOwner, Property
from app.models.property_change_request import (
    PropertyChangeAction,
    PropertyChangeRequest,
    PropertyChangeStatus,
)
from app.schemas.property_request import PropertyRequestAdminOut, PropertyRequestPayload
from app.schemas.audit_log import AuditLogOut
from app.schemas.config_list import ConfigListItemCreate, ConfigListItemOut, ConfigListItemUpdate
from app.schemas.fee_settings import FeeSettingCreate, FeeSettingOut
from app.schemas.installment import InstallmentCreate, InstallmentOut, InstallmentUpdate
from app.models.audit_log import AuditLog
from app.services.audit import record_audit
from app.models.application_review import (
    DECISION_APPROVED,
    DECISION_REJECTED,
    ApplicationReview,
)
from app.services.applicant_access import (
    IssuedLogin,
    ensure_applicant_login,
    review_history,
    find_credential,
    login_url,
    promote_applicant_credential,
    rejection_email_body,
    rotate_temp_password,
)
from app.services.dag_guard import ensure_dag_filled, member_ids_needing_dag
from app.services.member_search import SEARCH_MAX_LENGTH, member_search_clause
from app.services.property_duplicates import member_duplicate_plot
from app.services.registration_installment import add_registration_installment
from app.services.status_transition import claim_status_transition
from app.schemas.member import (
    ApplicationReviewHistory,
    ApproveResponse,
    MemberAuditEntry,
    MemberDetail,
    MemberFeeSummary,
    MemberProfile,
    MemberSummary,
    RejectRequest,
    RejectResponse,
    ResetPasswordResponse,
)
from app.schemas.picnic_payment import PicnicPaymentOut
from app.core.config import get_settings
from app.services.email import send_email, send_with_retries
from app.services.storage import save_upload_file, slugify_path_segment

router = APIRouter(prefix="/admin", tags=["admin"])

# Lost a race with another reviewer (or a double click) on the same submission.
_DECIDED_CONCURRENTLY = HTTPException(
    status_code=status.HTTP_409_CONFLICT,
    detail="This application was just decided by another reviewer; reload it",
)

# Columns MemberSummary serialises. List endpoints load only these instead of
# the ~40 member columns - the omitted ones include `member_signature`, a
# base64 blob in a Text column that used to be pulled for every row on every
# list call.
_SUMMARY_COLUMNS = (
    Member.id,
    Member.member_id,
    Member.status,
    Member.full_name,
    Member.mobile,
    Member.email,
    Member.created_at,
    Member.member_class,
    Member.resubmission_count,
)

# Bound on audit rows returned with a member profile.
_AUDIT_TRAIL_LIMIT = 50

# Optional windowing for the list endpoints (`limit`/`offset` params below).
# Omitted by default so existing clients keep receiving the full list; clients
# that pass a page size get an O(page) response instead of O(table).


class AttachmentKind(str, Enum):
    MEMBER_PHOTO = "member_photo"
    RECEIPT_PHOTO = "receipt_photo"


# kind -> (Member column, upload subfolder); mirrors the public submission route
_ATTACHMENT_TARGETS = {
    AttachmentKind.MEMBER_PHOTO: ("member_photo_path", "photos"),
    AttachmentKind.RECEIPT_PHOTO: ("receipt_photo_path", "receipts"),
}


@router.get("/submissions", response_model=list[MemberSummary])
async def list_submissions(
    status_filter: MemberStatus | None = Query(default=None, alias="status"),
    search: str | None = Query(default=None, max_length=SEARCH_MAX_LENGTH),
    limit: int | None = Query(default=None, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("membership.review")),
) -> list[MemberSummary]:
    query = select(Member).options(load_only(*_SUMMARY_COLUMNS))
    if status_filter is not None:
        query = query.where(Member.status == status_filter)
    search_clause = member_search_clause(search)
    if search_clause is not None:
        query = query.where(search_clause)
    query = query.order_by(Member.created_at.desc(), Member.id.desc())
    if offset:
        query = query.offset(offset)
    if limit is not None:
        query = query.limit(limit)
    result = await db.execute(query)
    members = list(result.scalars().all())
    needing_dag = await member_ids_needing_dag(db, [m.id for m in members])
    return [
        MemberSummary.model_validate(m).model_copy(update={"needs_dag": m.id in needing_dag})
        for m in members
    ]


@router.get("/submissions/{member_id}", response_model=MemberDetail)
async def get_submission(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("membership.review")),
) -> Member:
    member = await _get_member_or_404(db, member_id)
    return member


@router.get("/submissions/{member_id}/reviews", response_model=ApplicationReviewHistory)
async def list_submission_reviews(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("membership.review")),
) -> ApplicationReviewHistory:
    """Every review round of an application, oldest first."""
    await _get_member_or_404(db, member_id, eager=False)
    reviews = await review_history(db, member_id)
    return ApplicationReviewHistory(reviews=reviews)


class DagFillPayload(BaseModel):
    dag_no_cs: str | None = None
    dag_no_rs: str | None = None


@router.patch(
    "/submissions/{member_id}/properties/{property_id}/dag", response_model=MemberDetail
)
async def fill_property_dag(
    member_id: int,
    property_id: int,
    payload: DagFillPayload,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("membership.review")),
) -> Member:
    """Admin completes a dag the applicant did not know; clears dag_unknown."""
    cs = (payload.dag_no_cs or "").strip()
    rs = (payload.dag_no_rs or "").strip()
    if not cs and not rs:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail={
                "success": False,
                "code": "DAG_REQUIRED_FIELD",
                "message": "Enter at least one dag number.",
            },
        )
    member = await _get_member_or_404(db, member_id)
    prop = next((p for p in member.properties if p.id == property_id), None)
    if prop is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Property not found")
    if cs:
        prop.dag_no_cs = cs
    if rs:
        prop.dag_no_rs = rs
    prop.dag_unknown = False
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="property.dag_fill",
        entity_type="property",
        entity_id=str(prop.id),
        detail=f"member {member.id}: dag filled",
    )
    await db.commit()
    return member


@router.put("/submissions/{member_id}/photo", response_model=MemberDetail)
async def upload_member_photo(
    member_id: int,
    member_photo: UploadFile = File(..., alias="memberPhoto"),
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("membership.review")),
) -> Member:
    """Upload the member's photo on their behalf (same storage path as the
    public submission and the attachment replace route)."""
    member = await _get_member_or_404(db, member_id)
    member.member_photo_path = await save_upload_file(member_photo, f"photos/member_{member.id}")
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.photo_upload",
        entity_type="member",
        entity_id=str(member.id),
        detail="photo uploaded by admin",
    )
    await db.commit()
    return member


@router.put("/submissions/{member_id}/attachments/{kind}", response_model=MemberDetail)
async def replace_attachment(
    member_id: int,
    kind: AttachmentKind,
    file: UploadFile = File(...),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("membership.review")),
) -> Member:
    """Replace a member's photo or receipt, e.g. when the stored file is lost."""
    member = await _get_member_or_404(db, member_id)
    column, folder = _ATTACHMENT_TARGETS[kind]
    new_path = await save_upload_file(file, f"{folder}/member_{member.id}")
    setattr(member, column, new_path)
    await db.commit()
    # expire_on_commit=False keeps the eager-loaded graph loaded on `member`,
    # so returning it directly skips re-running the 5-query detail fetch.
    return member


@router.put("/submissions/{member_id}/documents/{doc_id}", response_model=MemberDetail)
async def replace_document(
    member_id: int,
    doc_id: int,
    file: UploadFile = File(...),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("membership.review")),
) -> Member:
    """Replace a property's applicable document, e.g. when the stored file is lost."""
    member = await _get_member_or_404(db, member_id)
    doc = await db.scalar(
        select(ApplicableDoc)
        .join(Property, ApplicableDoc.property_id == Property.id)
        .where(ApplicableDoc.id == doc_id, Property.member_id == member.id)
    )
    if doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")

    doc.file_path = await save_upload_file(
        file, f"documents/member_{member.id}/{slugify_path_segment(doc.doc_type)}"
    )
    await db.commit()
    return member


def _approval_email_body(full_name: str, member_code: str, username: str, temp_password: str) -> str:
    return (
        f"<p>Dear {html.escape(full_name)},</p>"
        "<p>Your membership has been approved.</p>"
        f"<p>Member ID: <b>{html.escape(member_code)}</b><br/>"
        f"Username: <b>{html.escape(username)}</b><br/>"
        f"Temporary password: <b>{html.escape(temp_password)}</b></p>"
        f'<p>Login: <a href="{html.escape(login_url())}">{html.escape(login_url())}</a></p>'
        "<p>Please log in with your member ID and change your password.</p>"
    )


def _record_review(
    db: AsyncSession,
    member: Member,
    admin: AdminUser,
    decision: str,
    reason: str | None = None,
    correction_fields: list[str] | None = None,
) -> None:
    db.add(
        ApplicationReview(
            member_id=member.id,
            round=(member.resubmission_count or 0) + 1,
            decision=decision,
            reason=reason,
            correction_fields=list(correction_fields or []),
            reviewed_by=admin.id,
        )
    )


async def _reapprove(db: AsyncSession, member: Member, admin: AdminUser) -> ApproveResponse:
    """A member re-queued to PENDING by their own core-field edit keeps the
    member ID and login from their original approval."""
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.reapprove",
        entity_type="member",
        entity_id=str(member.id),
        detail=f"reapproved {member.member_id}",
    )
    await db.commit()
    email_sent = await send_email(
        to=member.email,
        subject="Kaundia Member Registry - Membership Re-approved",
        html_body=(
            f"<p>Dear {html.escape(member.full_name)},</p>"
            "<p>Your membership has been reviewed and re-approved. "
            "Your existing member ID and login remain unchanged.</p>"
        ),
    )
    return ApproveResponse(member_id=member.member_id, email_sent=email_sent)


async def _issue_member_login(
    db: AsyncSession, member: Member, member_code: str
) -> tuple[str, str]:
    """First approval: a brand-new login, or the applicant's login promoted
    to sign in with the member ID. Returns (username, temporary password)."""
    credential = await find_credential(db, member.id)
    if credential is not None:
        temp_password = await promote_applicant_credential(credential, member_code)
        return credential.username, temp_password
    temp_password = generate_temp_password()
    username = member_code.lower()
    db.add(
        MemberCredential(
            member_id=member.id,
            username=username,
            password_hash=await hash_password_async(temp_password),
            must_change_password=True,
        )
    )
    return username, temp_password


@router.post("/submissions/{member_id}/approve", response_model=ApproveResponse)
async def approve_submission(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("approve_membership")),
) -> ApproveResponse:
    member = await _get_member_or_404(db, member_id, eager=False)
    if member.status == MemberStatus.APPROVED:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Already approved")
    if member.status == MemberStatus.REJECTED and member.member_id is None:
        # A first-time applicant must correct and resubmit first; approving
        # directly would skip that loop. (A re-reviewed existing member has
        # no correction login, so the committee may still approve them.)
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Application is rejected; wait for the applicant to resubmit",
        )
    await ensure_dag_filled(db, member.id)

    await claim_status_transition(
        db, member, MemberStatus.APPROVED, conflict=_DECIDED_CONCURRENTLY
    )
    member.reviewed_at = datetime.now(timezone.utc)
    member.reviewed_by = admin.id
    member.rejection_reason = None

    # A member ID is what marks an earlier approval - NOT an existing login:
    # rejected applicants hold a login but must still get their first ID.
    if member.member_id is not None:
        return await _reapprove(db, member, admin)

    generated_member_id = await _generate_member_id(db)
    if not is_valid_member_id(generated_member_id):
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="generated member id is malformed",
        )
    member.member_id = generated_member_id
    username, temp_password = await _issue_member_login(db, member, generated_member_id)
    await add_registration_installment(db, member)
    _record_review(db, member, admin, DECISION_APPROVED)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.approve",
        entity_type="member",
        entity_id=str(member.id),
        detail=f"approved as {generated_member_id} (round {(member.resubmission_count or 0) + 1})",
    )
    await db.commit()

    email_sent = await send_email(
        to=member.email,
        subject="Kaundia Member Registry - Membership Approved",
        html_body=_approval_email_body(member.full_name, generated_member_id, username, temp_password),
    )
    return ApproveResponse(member_id=generated_member_id, email_sent=email_sent)


def _rejection_email_body(
    full_name: str,
    reason: str,
    fields: list[str] | None = None,
    login: IssuedLogin | None = None,
) -> str:
    return rejection_email_body(full_name, reason, fields, login)


async def _latest_correction_fields(db: AsyncSession, member_pk: int) -> list[str]:
    latest = (
        await db.execute(
            select(ApplicationReview.correction_fields)
            .where(
                ApplicationReview.member_id == member_pk,
                ApplicationReview.decision == DECISION_REJECTED,
            )
            .order_by(ApplicationReview.id.desc())
            .limit(1)
        )
    ).scalar_one_or_none()
    return list(latest or [])


async def _notify_rejection(
    db: AsyncSession, member: Member, login: IssuedLogin | None, fields: list[str]
) -> bool:
    """Email the applicant their rejection (with retries) and record the
    outcome on the member so a failure stays visible and re-sendable."""
    sent = await send_with_retries(
        lambda: send_email(
            to=member.email,
            subject="উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি - আবেদনের আপডেট",
            html_body=_rejection_email_body(
                member.full_name, member.rejection_reason or "", fields, login
            ),
        )
    )
    member.notification_status = "sent" if sent else "failed"
    await db.commit()
    return sent


@router.post("/submissions/{member_id}/reject", response_model=RejectResponse)
async def reject_submission(
    member_id: int,
    payload: RejectRequest,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("approve_membership")),
) -> RejectResponse:
    member = await _get_member_or_404(db, member_id, eager=False)
    if member.status == MemberStatus.REJECTED:
        # Double click / two reviewers: one rejection per submitted round.
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Already rejected")
    # Atomic claim: approve and reject racing on one round can no longer both
    # commit (duplicate review rows, member ID issued on a rejected record).
    await claim_status_transition(
        db, member, MemberStatus.REJECTED, conflict=_DECIDED_CONCURRENTLY
    )
    member.reviewed_at = datetime.now(timezone.utc)
    member.reviewed_by = admin.id
    member.rejection_reason = payload.reason
    # Only a first-time applicant (no member ID) gets the correction login; a
    # rejected re-review of an existing member keeps their member login.
    login = await ensure_applicant_login(db, member) if member.member_id is None else None
    _record_review(
        db, member, admin, DECISION_REJECTED, payload.reason, payload.correction_fields
    )
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.reject",
        entity_type="member",
        entity_id=str(member.id),
        detail=payload.reason,
    )
    await db.commit()

    email_sent = await _notify_rejection(db, member, login, payload.correction_fields)
    return RejectResponse(status="rejected", email_sent=email_sent)


async def _fresh_applicant_login(db: AsyncSession, member: Member) -> IssuedLogin | None:
    """Re-issue the applicant's login with a new temporary password (the old
    one is only stored hashed). None for a member who already has an ID."""
    if member.member_id is not None:
        return None
    credential = await find_credential(db, member.id)
    if credential is None:
        return await ensure_applicant_login(db, member)
    return IssuedLogin(
        username=credential.username, temp_password=await rotate_temp_password(credential)
    )


@router.post(
    "/submissions/{member_id}/resend-notification", response_model=RejectResponse
)
async def resend_rejection_notification(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("approve_membership")),
) -> RejectResponse:
    member = await _get_member_or_404(db, member_id, eager=False)
    if member.status != MemberStatus.REJECTED or member.notification_status != "failed":
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="No failed rejection notification to resend",
        )
    # The failed email carried the only copy of the temporary password.
    login = await _fresh_applicant_login(db, member)
    fields = await _latest_correction_fields(db, member.id)
    email_sent = await _notify_rejection(db, member, login, fields)
    return RejectResponse(status="rejected", email_sent=email_sent)


@router.post(
    "/submissions/{member_id}/resend-credentials", response_model=RejectResponse
)
async def resend_applicant_credentials(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("approve_membership")),
) -> RejectResponse:
    """Applicant lost their login: rotate the temporary password and re-send
    the rejection email (reason, corrections, login link)."""
    member = await _get_member_or_404(db, member_id, eager=False)
    if member.status != MemberStatus.REJECTED or member.member_id is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Only a rejected applicant's login can be re-sent",
        )
    login = await _fresh_applicant_login(db, member)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.applicant_login_resent",
        entity_type="member",
        entity_id=str(member.id),
        detail=None,
    )
    await db.commit()
    fields = await _latest_correction_fields(db, member.id)
    email_sent = await _notify_rejection(db, member, login, fields)
    return RejectResponse(status="rejected", email_sent=email_sent)


# --- Property change requests ----------------------------------------------
# Members submit add/edit/delete requests against their own properties; these
# endpoints are the committee's review desk. Approval applies the stored
# payload to the `properties` tables in one commit; cancellation records the
# reason and emails it to the member.


async def _load_request_or_404(db: AsyncSession, request_id: int) -> PropertyChangeRequest:
    result = await db.execute(
        select(PropertyChangeRequest).where(PropertyChangeRequest.id == request_id)
    )
    request = result.scalar_one_or_none()
    if request is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Request not found")
    return request


def _request_admin_out(
    request: PropertyChangeRequest, member: Member
) -> PropertyRequestAdminOut:
    return PropertyRequestAdminOut(
        id=request.id,
        member_id=request.member_id,
        action=request.action.value,
        property_id=request.property_id,
        payload=request.payload,
        status=request.status.value,
        cancel_reason=request.cancel_reason,
        reviewed_at=request.reviewed_at,
        created_at=request.created_at,
        member_name=member.full_name,
        member_code=member.member_id,
    )


async def _apply_property_payload(db: AsyncSession, request: PropertyChangeRequest) -> None:
    """Apply an approved request to the property tables. Raises 409 when the
    target property no longer exists (e.g. the member was deleted while the
    request sat in the queue)."""
    payload = PropertyRequestPayload.model_validate(request.payload)

    if request.action == PropertyChangeAction.ADD:
        if await member_duplicate_plot(
            db,
            request.member_id,
            dag_no_rs=payload.dag_no_rs,
            dag_no_cs=payload.dag_no_cs,
            land_quantity=payload.land_quantity,
        ):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="DUPLICATE_PROPERTY",
            )
        db.add(
            Property(
                member_id=request.member_id,
                property_type=payload.property_type,
                property_type_other=payload.property_type_other,
                khatian_no=payload.khatian_no,
                dag_no_cs=payload.dag_no_cs,
                dag_no_rs=payload.dag_no_rs,
                holding_number=payload.holding_number,
                land_quantity=payload.land_quantity,
                my_share_quantity=payload.my_share_quantity,
                ownership=payload.ownership,
                joint_owner_count=payload.joint_owner_count,
                co_owners=[
                    CoOwner(owner_name=co.owner_name, owner_phone=co.owner_phone)
                    for co in payload.co_owners
                ],
                applicable_docs=[
                    ApplicableDoc(doc_type=doc.doc_type, file_path=doc.keep_path)
                    for doc in payload.docs
                ],
            )
        )
        return

    property_result = await db.execute(
        select(Property)
        .options(
            selectinload(Property.co_owners),
            selectinload(Property.applicable_docs),
        )
        .where(Property.id == request.property_id)
    )
    property_ = property_result.scalar_one_or_none()
    if property_ is None or property_.member_id != request.member_id:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="The property this request targets no longer exists.",
        )

    if request.action == PropertyChangeAction.EDIT:
        property_.property_type = payload.property_type
        property_.property_type_other = payload.property_type_other
        property_.khatian_no = payload.khatian_no
        property_.dag_no_cs = payload.dag_no_cs
        property_.dag_no_rs = payload.dag_no_rs
        property_.holding_number = payload.holding_number
        property_.land_quantity = payload.land_quantity
        property_.my_share_quantity = payload.my_share_quantity
        property_.ownership = payload.ownership
        property_.joint_owner_count = payload.joint_owner_count
        # Replacing the relationship collections lets the delete-orphan
        # cascade retire removed co-owners/docs in the same commit.
        property_.co_owners = [
            CoOwner(owner_name=co.owner_name, owner_phone=co.owner_phone)
            for co in payload.co_owners
        ]
        property_.applicable_docs = [
            ApplicableDoc(doc_type=doc.doc_type, file_path=doc.keep_path)
            for doc in payload.docs
        ]
        return

    # DELETE: explicit child-first deletes (same pattern as delete_member)
    # instead of the ORM cascade's per-property lazy loads.
    for table in (CoOwner, ApplicableDoc):
        await db.execute(table.__table__.delete().where(table.property_id == property_.id))
    await db.execute(Property.__table__.delete().where(Property.id == property_.id))


_PROPERTY_ACTION_PAST_TENSE = {
    PropertyChangeAction.ADD: "added",
    PropertyChangeAction.EDIT: "updated",
    PropertyChangeAction.DELETE: "removed",
}


def _property_decision_email_body(full_name: str, action: PropertyChangeAction, reason: str | None) -> str:
    """Bilingual (Bangla + English) decision notice; the cancel reason is
    admin-typed free text and is HTML-escaped."""
    name = html.escape(full_name)
    contact = html.escape(get_settings().smtp_from)
    bn_action = {"add": "সম্পত্তি যুক্ত", "edit": "সম্পত্তির তথ্য হালনাগাদ", "delete": "সম্পত্তি মুছে ফেলা"}
    en_action = _PROPERTY_ACTION_PAST_TENSE[action]
    if reason is None:
        return (
            f"<p>প্রিয় {name},</p>"
            f"<p>আপনার {bn_action[action.value]}-এর অনুরোধটি পরীক্ষা করে অনুমোদন করা হয়েছে।</p>"
            f"<p>যোগাযোগ: {contact}</p>"
            "<hr/>"
            f"<p>Dear {name},</p>"
            f"<p>Your property {en_action} request has been reviewed and approved.</p>"
            f"<p>Contact: {contact}</p>"
        )
    safe_reason = html.escape(reason)
    return (
        f"<p>প্রিয় {name},</p>"
        f"<p>আপনার {bn_action[action.value]}-এর অনুরোধটি অনুমোদিত হয়নি।</p>"
        f"<p><b>কারণ:</b> {safe_reason}</p>"
        "<p>প্রয়োজনীয় সংশোধন করে আপনি নতুন করে অনুরোধ করতে পারবেন। "
        f"যোগাযোগ: {contact}</p>"
        "<hr/>"
        f"<p>Dear {name},</p>"
        f"<p>Your property {en_action} request was not approved.</p>"
        f"<p><b>Reason:</b> {safe_reason}</p>"
        "<p>You may correct the issue and submit a new request. "
        f"Contact: {contact}</p>"
    )


@router.get("/property-requests", response_model=list[PropertyRequestAdminOut])
async def list_property_requests(
    status_filter: PropertyChangeStatus | None = Query(default=None, alias="status"),
    limit: int | None = Query(default=None, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("property.review")),
) -> list[PropertyRequestAdminOut]:
    query = (
        select(PropertyChangeRequest, Member)
        .join(Member, Member.id == PropertyChangeRequest.member_id)
        .order_by(PropertyChangeRequest.created_at.desc(), PropertyChangeRequest.id.desc())
    )
    if status_filter is not None:
        query = query.where(PropertyChangeRequest.status == status_filter)
    if offset:
        query = query.offset(offset)
    if limit is not None:
        query = query.limit(limit)
    rows = (await db.execute(query)).all()
    return [_request_admin_out(request, member) for request, member in rows]


@router.post("/property-requests/{request_id}/approve", response_model=PropertyRequestAdminOut)
async def approve_property_request(
    request_id: int,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("property.review")),
) -> PropertyRequestAdminOut:
    request = await _load_request_or_404(db, request_id)
    member = await _get_member_or_404(db, request.member_id, eager=False)
    if request.status != PropertyChangeStatus.PENDING:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Only pending requests can be approved.",
        )

    await _apply_property_payload(db, request)
    request.status = PropertyChangeStatus.APPROVED
    request.reviewed_by = admin.id
    request.reviewed_at = datetime.now(timezone.utc)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="property.request.approve",
        entity_type="property_change_request",
        entity_id=str(request.id),
        detail=f"member_id={request.member_id} action={request.action.value} property_id={request.property_id}",
    )
    await db.commit()

    # A failed notification must not fail the committed decision, matching
    # how member approvals treat email failures.
    await send_email(
        to=member.email,
        subject="উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি - Property Request Approved",
        html_body=_property_decision_email_body(member.full_name, request.action, None),
    )
    return _request_admin_out(request, member)


@router.post("/property-requests/{request_id}/cancel", response_model=PropertyRequestAdminOut)
async def cancel_property_request(
    request_id: int,
    payload: RejectRequest,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("property.review")),
) -> PropertyRequestAdminOut:
    request = await _load_request_or_404(db, request_id)
    member = await _get_member_or_404(db, request.member_id, eager=False)
    if request.status != PropertyChangeStatus.PENDING:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Only pending requests can be cancelled.",
        )

    request.status = PropertyChangeStatus.CANCELLED
    request.cancel_reason = payload.reason
    request.reviewed_by = admin.id
    request.reviewed_at = datetime.now(timezone.utc)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="property.request.cancel",
        entity_type="property_change_request",
        entity_id=str(request.id),
        detail=f"member_id={request.member_id} action={request.action.value} reason={payload.reason}",
    )
    await db.commit()

    email_sent = await send_with_retries(
        lambda: send_email(
            to=member.email,
            subject="উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি - Property Request Update",
            html_body=_property_decision_email_body(
                member.full_name, request.action, request.cancel_reason
            ),
        )
    )
    return _request_admin_out(request, member)


@router.get("/members", response_model=list[MemberSummary])
async def list_members(
    search: str | None = Query(default=None, max_length=SEARCH_MAX_LENGTH),
    limit: int | None = Query(default=None, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("member.view_all")),
) -> list[MemberSummary]:
    query = select(Member).options(load_only(*_SUMMARY_COLUMNS))
    search_clause = member_search_clause(search)
    if search_clause is not None:
        query = query.where(search_clause)
    query = query.order_by(Member.created_at.desc(), Member.id.desc())
    if offset:
        query = query.offset(offset)
    if limit is not None:
        query = query.limit(limit)
    members_result = await db.execute(query)
    members = list(members_result.scalars().all())

    # One grouped query for every member's overdue count rather than a
    # per-member lookup; honours the same window as the member page so the
    # aggregate stays proportional to the page, not the table.
    due_query = (
        select(Installment.member_id, func.count())
        .where(Installment.status == InstallmentStatus.DUE)
        .group_by(Installment.member_id)
    )
    if members:
        due_query = due_query.where(Installment.member_id.in_([m.id for m in members]))
    due_counts_result = await db.execute(due_query)
    due_counts = dict(due_counts_result.all())

    return [
        MemberSummary(
            id=member.id,
            member_id=member.member_id,
            status=member.status,
            full_name=member.full_name,
            mobile=member.mobile,
            email=member.email,
            created_at=member.created_at,
            member_class=member.member_class,
            due_installments=due_counts.get(member.id, 0),
        )
        for member in members
    ]


@router.get("/members/{member_id}", response_model=MemberProfile)
async def get_member_profile(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("member.view_all")),
) -> MemberProfile:
    """Full member record for the admin detail drawer.

    Gated on `member.view_all` (403 otherwise); members authenticate against a
    different token type and never reach `get_current_admin`.
    """
    member = await _get_member_or_404(db, member_id)

    installments = list(
        (
            await db.execute(
                select(Installment)
                .where(Installment.member_id == member_id)
                .order_by(Installment.year.desc(), Installment.month.desc())
            )
        )
        .scalars()
        .all()
    )
    picnic_payments = list(
        (
            await db.execute(
                select(PicnicPayment)
                .options(noload(PicnicPayment.member))
                .where(PicnicPayment.member_id == member_id)
                .order_by(PicnicPayment.payment_date.desc(), PicnicPayment.id.desc())
            )
        )
        .scalars()
        .all()
    )
    audit_rows = (
        await db.execute(
            select(AuditLog, AdminUser.name)
            .outerjoin(AdminUser, AdminUser.id == AuditLog.actor_admin_id)
            .where(AuditLog.entity_type == "member", AuditLog.entity_id == str(member_id))
            .order_by(AuditLog.created_at.desc(), AuditLog.id.desc())
            .limit(_AUDIT_TRAIL_LIMIT)
        )
    ).all()
    reviewed_by_name = (
        await db.scalar(select(AdminUser.name).where(AdminUser.id == member.reviewed_by))
        if member.reviewed_by is not None
        else None
    )

    detail = MemberDetail.model_validate(member)
    due = [i for i in installments if i.status == InstallmentStatus.DUE]
    paid = [i for i in installments if i.status == InstallmentStatus.PAID]
    return MemberProfile(
        **detail.model_dump(),
        updated_at=member.updated_at,
        reviewed_by_name=reviewed_by_name,
        fee_summary=MemberFeeSummary(
            due_count=len(due),
            paid_count=len(paid),
            due_total=float(sum(i.amount for i in due)),
            paid_total=float(sum(i.amount for i in paid)),
        ),
        installments=[InstallmentOut.model_validate(i) for i in installments],
        picnic_payments=[PicnicPaymentOut.model_validate(p) for p in picnic_payments],
        audit_trail=[
            MemberAuditEntry(
                id=log.id,
                action=log.action,
                detail=log.detail,
                actor_name=actor_name,
                created_at=log.created_at,
            )
            for log, actor_name in audit_rows
        ],
    )


@router.get("/members/{member_id}/installments", response_model=list[InstallmentOut])
async def list_member_installments(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_finance")),
) -> list[Installment]:
    await _require_member_exists(db, member_id)
    result = await db.execute(
        select(Installment)
        .where(Installment.member_id == member_id)
        .order_by(Installment.year, Installment.month)
    )
    return list(result.scalars().all())


@router.post(
    "/members/{member_id}/installments",
    response_model=InstallmentOut,
    status_code=status.HTTP_201_CREATED,
)
async def create_installment(
    member_id: int,
    payload: InstallmentCreate,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_finance")),
) -> Installment:
    await _require_member_exists(db, member_id)
    installment = Installment(
        member_id=member_id, year=payload.year, month=payload.month, amount=payload.amount
    )
    db.add(installment)
    await db.commit()
    await db.refresh(installment)
    return installment


@router.delete("/members/{member_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_member(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("member.manage")),
) -> None:
    await _require_member_exists(db, member_id)

    # Explicit set-based deletes instead of the ORM cascade. `db.delete(member)`
    # has to load every property, co-owner, document, nominee, credential and
    # installment first (and, because Property's children are lazily loaded,
    # issue one SELECT per property) - a burst of N+1 round-trips. These six
    # statements delete the same rows in constant round-trips regardless of how
    # much data the member owns, in child-first order so no FK is violated.
    property_ids = select(Property.id).where(Property.member_id == member_id)
    await db.execute(delete(CoOwner).where(CoOwner.property_id.in_(property_ids)))
    await db.execute(delete(ApplicableDoc).where(ApplicableDoc.property_id.in_(property_ids)))
    await db.execute(delete(Property).where(Property.member_id == member_id))
    await db.execute(delete(Nominee).where(Nominee.member_id == member_id))
    await db.execute(delete(MemberCredential).where(MemberCredential.member_id == member_id))
    await db.execute(delete(Installment).where(Installment.member_id == member_id))
    await db.execute(delete(Member).where(Member.id == member_id))
    await db.commit()


@router.post(
    "/members/{member_id}/reset-password", response_model=ResetPasswordResponse
)
async def reset_member_password(
    member_id: int,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("member.manage")),
) -> ResetPasswordResponse:
    """Issue a new temporary password for the member's login and email it.

    Only members with a credential (i.e. approved ones) can be reset - a
    pending or rejected applicant has no login to reset.
    """
    member = await _get_member_or_404(db, member_id, eager=False)
    credential_result = await db.execute(
        select(MemberCredential).where(MemberCredential.member_id == member.id)
    )
    credential = credential_result.scalar_one_or_none()
    if credential is None or not member.member_id:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="This member has no login yet. Reset is available after approval.",
        )

    # Random per reset: a shared fixed password would let anyone who knows it
    # take over a freshly reset account before its owner signs in. The member
    # must still change it on first sign-in (must_change_password).
    temp_password = generate_temp_password()
    credential.password_hash = await hash_password_async(temp_password)
    credential.must_change_password = True
    # Revoke any session signed in with the old password.
    credential.token_version += 1
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="member.reset_password",
        entity_type="member",
        entity_id=str(member.id),
        detail=f"password reset for {member.member_id}",
    )
    await db.commit()

    login_url = get_settings().frontend_base_url.rstrip("/") + "/login"
    email_sent = await send_email(
        to=member.email,
        subject="Kaundia Member Registry - Password Reset",
        html_body=(
            f"<p>Dear {html.escape(member.full_name)},</p>"
            "<p>Your account password has been reset by an administrator. "
            "Please use the new credentials below to sign in.</p>"
            f"<p>Member ID: <b>{html.escape(member.member_id)}</b><br/>"
            f"Username: <b>{html.escape(credential.username)}</b><br/>"
            f"New temporary password: <b>{html.escape(temp_password)}</b></p>"
            f"<p>Website: <a href=\"{login_url}\">{login_url}</a></p>"
            "<p>For your security, you will be asked to change this password "
            "after signing in. Please do not share this email with anyone.</p>"
            "<hr/>"
            "<p style=\"color:#6b7280;font-size:12px\">This is an automated "
            "message from the উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি "
            "member registry. If you did not expect this reset, please "
            "contact the association office.</p>"
        ),
    )
    return ResetPasswordResponse(
        member_id=member.member_id,
        email_sent=email_sent,
        temporary_password=None if email_sent else temp_password,
    )


@router.patch("/installments/{installment_id}", response_model=InstallmentOut)
async def update_installment(
    installment_id: int,
    payload: InstallmentUpdate,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_finance")),
) -> Installment:
    result = await db.execute(select(Installment).where(Installment.id == installment_id))
    installment = result.scalar_one_or_none()
    if installment is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Installment not found")

    installment.status = payload.status
    installment.paid_at = datetime.now(timezone.utc) if payload.status.value == "paid" else None
    await db.commit()
    # expire_on_commit=False: every field InstallmentOut reads is already loaded
    # or just assigned, so an extra SELECT here would only add a round-trip.
    return installment


@router.get("/fee-settings", response_model=list[FeeSettingOut])
async def list_active_fee_settings(
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_fee_settings")),
) -> list[FeeSetting]:
    result = await db.execute(select(FeeSetting).where(FeeSetting.status == 1).order_by(FeeSetting.key))
    return list(result.scalars().all())


@router.get("/fee-settings/{key}/history", response_model=list[FeeSettingOut])
async def get_fee_setting_history(
    key: str,
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_fee_settings")),
) -> list[FeeSetting]:
    result = await db.execute(
        select(FeeSetting).where(FeeSetting.key == key).order_by(FeeSetting.start_date.desc())
    )
    return list(result.scalars().all())


@router.post("/fee-settings", response_model=FeeSettingOut, status_code=status.HTTP_201_CREATED)
async def create_fee_setting_version(
    payload: FeeSettingCreate,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("manage_fee_settings")),
) -> FeeSetting:
    # Close out the current active version for this key (never leave two
    # active rows, or the two writes racing/half-committed would leave zero).
    result = await db.execute(
        select(FeeSetting).where(FeeSetting.key == payload.key, FeeSetting.status == 1)
    )
    current = result.scalar_one_or_none()
    today = date.today()
    new_start_date = payload.start_date or today
    if current is not None:
        # A rate scheduled for later keeps the current one running until the
        # day before it starts; closing it today would leave days with no rate.
        current.end_date = new_start_date - timedelta(days=1) if new_start_date > today else today
        current.status = 0

    new_version = FeeSetting(
        key=payload.key,
        value=payload.value,
        unit=payload.unit,
        # New fee types default to 'other' (the Other Fees page) unless the
        # committee marks them 'installment'; unspecified keeps the previous
        # version's category so a routine rate update never re-categorizes.
        fee_category=(
            payload.fee_category
            or (current.fee_category if current is not None else "other")
        ),
        start_date=new_start_date,
        end_date=None,
        status=1,
        created_by=admin.id,
    )
    db.add(new_version)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="fee_settings.new_version",
        entity_type="fee_settings",
        entity_id=payload.key,
        # Actor role, old value and effective date are recorded alongside the
        # user id so a super_admin change is auditable exactly like any other.
        detail=(
            f"role={admin.role.value} value={payload.value}"
            f" old_value={current.value if current is not None else None}"
            f" start_date={new_start_date}"
        ),
    )
    await db.commit()
    await db.refresh(new_version)
    return new_version


@router.get("/audit-log", response_model=list[AuditLogOut])
async def list_audit_log(
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("view_audit_log")),
) -> list[AuditLog]:
    result = await db.execute(
        select(AuditLog).order_by(AuditLog.created_at.desc()).limit(limit).offset(offset)
    )
    return list(result.scalars().all())


# Categories retired from the config lists - payment accounts moved to the
# admin-managed payment_accounts table. Rows are kept in the DB but are no
# longer listed or editable here.
RETIRED_CONFIG_CATEGORIES = ("payment_account",)


@router.get("/config-lists", response_model=list[ConfigListItemOut])
async def list_config_list_items(
    category: str | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
    _admin: AdminUser = Depends(require_permission("manage_system_config")),
) -> list[ConfigListItem]:
    query = select(ConfigListItem).order_by(ConfigListItem.category, ConfigListItem.sort_order)
    if category:
        query = query.where(ConfigListItem.category == category)
    query = query.where(ConfigListItem.category.notin_(RETIRED_CONFIG_CATEGORIES))
    result = await db.execute(query)
    return list(result.scalars().all())


@router.post(
    "/config-lists", response_model=ConfigListItemOut, status_code=status.HTTP_201_CREATED
)
async def create_config_list_item(
    payload: ConfigListItemCreate,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("manage_system_config")),
) -> ConfigListItem:
    if payload.category in RETIRED_CONFIG_CATEGORIES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Category '{payload.category}' is managed elsewhere now",
        )
    existing = await db.execute(
        select(ConfigListItem).where(
            ConfigListItem.category == payload.category, ConfigListItem.value == payload.value
        )
    )
    if existing.scalar_one_or_none() is not None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"'{payload.value}' already exists in category '{payload.category}'",
        )

    item = ConfigListItem(
        category=payload.category,
        value=payload.value,
        label=payload.label,
        sort_order=payload.sort_order,
    )
    db.add(item)
    record_audit(
        db,
        actor_admin_id=admin.id,
        action="config_list.create",
        entity_type="config_list_item",
        entity_id=f"{payload.category}:{payload.value}",
        detail=f"label={payload.label}",
    )
    await db.commit()
    await db.refresh(item)
    return item


@router.patch("/config-lists/{item_id}", response_model=ConfigListItemOut)
async def update_config_list_item(
    item_id: int,
    payload: ConfigListItemUpdate,
    db: AsyncSession = Depends(get_db),
    admin: AdminUser = Depends(require_permission("manage_system_config")),
) -> ConfigListItem:
    result = await db.execute(select(ConfigListItem).where(ConfigListItem.id == item_id))
    item = result.scalar_one_or_none()
    if item is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Config list item not found")

    updates = payload.model_dump(exclude_unset=True)
    if "is_active" in updates:
        updates["is_active"] = 1 if updates["is_active"] else 0
    for field, value in updates.items():
        setattr(item, field, value)

    record_audit(
        db,
        actor_admin_id=admin.id,
        action="config_list.update",
        entity_type="config_list_item",
        entity_id=f"{item.category}:{item.value}",
        detail=f"updates={updates}",
    )
    await db.commit()
    # unlike installment/fee_settings updates above, `updated_at` here is a
    # server-side `onupdate` value the ORM hasn't seen - refresh to load it
    # instead of letting response serialization trigger an implicit (illegal
    # in async) lazy load.
    await db.refresh(item)
    return item



@router.get("/picnic-payments")
async def list_picnic_payments(
    member_id: int | None = Query(default=None),
    date_from: date | None = Query(default=None),
    date_to: date | None = Query(default=None),
    _admin: AdminUser = Depends(require_permission("manage_finance")),
    db: AsyncSession = Depends(get_db),
) -> dict:
    query = (
        select(PicnicPayment)
        .options(selectinload(PicnicPayment.member))
        .where(
            *[
                condition
                for condition in (
                    PicnicPayment.member_id == member_id if member_id is not None else None,
                    PicnicPayment.payment_date >= date_from if date_from is not None else None,
                    PicnicPayment.payment_date <= date_to if date_to is not None else None,
                )
                if condition is not None
            ]
        )
        .order_by(PicnicPayment.payment_date.desc(), PicnicPayment.id.desc())
    )

    result = await db.execute(query)
    payments = result.scalars().all()

    # Summary over the same filtered set, done in SQL rather than summing in
    # Python so the aggregation stays correct as the list grows.
    summary_query = select(
        func.count(PicnicPayment.id),
        func.coalesce(func.sum(case((PicnicPayment.status == "approved", PicnicPayment.total), else_=0)), 0),
    ).where(
        *[
            condition
            for condition in (
                PicnicPayment.member_id == member_id if member_id is not None else None,
                PicnicPayment.payment_date >= date_from if date_from is not None else None,
                PicnicPayment.payment_date <= date_to if date_to is not None else None,
            )
            if condition is not None
        ]
    )
    count, total_collected = (await db.execute(summary_query)).one()

    return {
        "items": [
            {
                **PicnicPaymentOut.model_validate(payment).model_dump(mode="json"),
                "member_name": payment.member.full_name if payment.member else None,
            }
            for payment in payments
        ],
        "total_collected": float(total_collected),
        "count": count,
    }



async def _get_member_or_404(db: AsyncSession, member_id: int, *, eager: bool = True) -> Member:
    """Fetch a member, optionally with the full detail graph.

    ``eager=False`` is for callers that only touch scalar columns (approve,
    reject) - it skips the 4 extra SELECTs the detail graph costs.
    """
    query = select(Member).where(Member.id == member_id)
    if eager:
        query = query.options(
            selectinload(Member.properties).selectinload(Property.co_owners),
            selectinload(Member.properties).selectinload(Property.applicable_docs),
            selectinload(Member.nominees),
        )
    result = await db.execute(query)
    member = result.scalar_one_or_none()
    if member is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Submission not found")
    return member


async def _require_member_exists(db: AsyncSession, member_id: int) -> None:
    """404 if the member is absent, with a single COUNT instead of the full
    5-query detail graph the old existence check ran."""
    exists = await db.scalar(
        select(func.count()).select_from(Member).where(Member.id == member_id)
    )
    if not exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Submission not found")


MEMBER_ID_PREFIX = "UKAMKS-"
MEMBER_ID_PATTERN = re.compile(rf"^{MEMBER_ID_PREFIX}\d+$")


def is_valid_member_id(value: str) -> bool:
    """True for well-formed member ids (e.g. UKAMKS-1). Case-sensitive by
    convention; logins normalize case separately via credential usernames."""
    return bool(MEMBER_ID_PATTERN.match(value))


async def _generate_member_id(db: AsyncSession) -> str:
    """Mint the next UKAMKS-N from the global member_id_sequence row.

    The row is selected FOR UPDATE (a no-op on SQLite's single-writer lock,
    a real row lock on Postgres) so concurrent approvals serialize instead
    of drawing the same number. Deleted members never free their number.
    """
    result = await db.execute(
        select(MemberIdSequence).where(MemberIdSequence.id == 1).with_for_update()
    )
    seq = result.scalar_one_or_none()
    if seq is None:
        seq = MemberIdSequence(id=1, value=0)
        db.add(seq)
        await db.flush()
    seq.value += 1
    return f"{MEMBER_ID_PREFIX}{seq.value}"
