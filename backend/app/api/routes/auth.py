import html
import math
from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, Request, Response, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.feature_flags import is_enabled
from app.core.password_policy import check_new_password
from app.core.rate_limit import SlidingWindowRateLimiter
from app.core.session_cookie import for_client, set_refresh_cookie
from app.core.permissions import ROLE_DEFAULT_PERMISSIONS, get_effective_permissions
from app.core.deps import MediaSubject, get_media_subject
from app.core.security import (
    ADMIN_ROLES,
    MEDIA_TOKEN_EXPIRE_MINUTES,
    create_access_token,
    create_media_token,
    create_refresh_token,
    decode_token,
    hash_password_async,
    verify_password_async,
)
from app.db.session import get_db
from app.models.admin import AdminUser
from app.models.credential import MemberCredential
from app.models.member import Member
from app.models.password_reset import PasswordResetToken
from app.schemas.auth import (
    MediaTokenResponse,
    AdminLoginRequest,
    ForgotPasswordRequest,
    LoginRequest,
    MemberLoginRequest,
    ResetPasswordOK,
    ResetPasswordRequest,
    TokenResponse,
)
from app.services import login_identity
from app.services.audit import record_audit
from app.services.breached_password import BREACHED_MESSAGE, PASSWORD_BREACHED, is_breached
from app.services.applicant_access import (
    APPLICANT_PERMISSIONS,
    can_reset_password,
    token_role_for,
)
from app.services.email import send_email
from app.services.normalization import mobile_lookup_variants

router = APIRouter(tags=["auth"])

# Brute-force / credential-stuffing guard, keyed by the submitted identifier
# (not IP: behind the reverse proxy every client shares one address). Only
# failed attempts count, so a user who logs in correctly is never throttled.
LOGIN_MAX_FAILURES = 10
LOGIN_FAILURE_WINDOW_SECONDS = 15 * 60
login_failure_limiter = SlidingWindowRateLimiter(LOGIN_MAX_FAILURES, LOGIN_FAILURE_WINDOW_SECONDS)

# Stops /forgot-password being used to flood a victim's inbox.
RESET_REQUESTS_PER_HOUR = 3
reset_request_limiter = SlidingWindowRateLimiter(RESET_REQUESTS_PER_HOUR, 60 * 60)


def _too_many_requests(retry_after: float) -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_429_TOO_MANY_REQUESTS,
        detail="Too many attempts. Please try again later.",
        headers={"Retry-After": str(max(1, math.ceil(retry_after)))},
    )


def _ensure_login_allowed(identifier: str) -> None:
    retry_after = login_failure_limiter.retry_after(identifier)
    if retry_after is not None:
        raise _too_many_requests(retry_after)


def _invalid_credentials(identifier: str) -> HTTPException:
    login_failure_limiter.record(identifier)
    return HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")

MEMBER_PERMISSIONS = sorted(ROLE_DEFAULT_PERMISSIONS["member"])


async def _admin_token_response(db: AsyncSession, admin: AdminUser) -> TokenResponse:
    permissions = sorted(await get_effective_permissions(db, admin))
    return TokenResponse(
        access_token=create_access_token(str(admin.id), admin.role.value, admin.token_version),
        refresh_token=create_refresh_token(str(admin.id), admin.role.value, admin.token_version),
        role=admin.role.value,
        permissions=permissions,
    )


async def _member_token_response(db: AsyncSession, credential: MemberCredential) -> TokenResponse:
    """Full member session once a member ID exists; before that (a rejected or
    resubmitted applicant) only the limited applicant session."""
    row = (
        await db.execute(
            select(Member.member_id, Member.status).where(Member.id == credential.member_id)
        )
    ).first()
    role = token_role_for(row.member_id, row.status) if row else "member"
    permissions = MEMBER_PERMISSIONS if role == "member" else APPLICANT_PERMISSIONS
    return TokenResponse(
        access_token=create_access_token(str(credential.member_id), role, credential.token_version),
        refresh_token=create_refresh_token(str(credential.member_id), role, credential.token_version),
        must_change_password=credential.must_change_password,
        role=role,
        permissions=permissions,
    )


async def _audit_login(db: AsyncSession, tokens: TokenResponse) -> None:
    """Record a successful sign-in. Failed attempts are not stored: the typed
    identifier is unverified (sometimes a mistyped password) and attempts are
    already throttled by ``login_failure_limiter``."""
    payload = decode_token(tokens.access_token) or {}
    account_id = str(payload.get("sub", ""))
    is_admin = tokens.role in ADMIN_ROLES
    record_audit(
        db,
        actor_admin_id=int(account_id) if is_admin and account_id.isdigit() else None,
        action="auth.login",
        entity_type="admin_user" if is_admin else "member",
        entity_id=account_id,
        detail=f"role={tokens.role}",
    )
    await db.commit()


def _ambiguous_identifier(identity: login_identity.LoginIdentity) -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_409_CONFLICT,
        detail={
            "code": "LOGIN_AMBIGUOUS_IDENTIFIER",
            "kind": "mobile" if identity.kind == "phone" else "email",
        },
    )


@router.post("/login", response_model=TokenResponse)
async def login(
    payload: LoginRequest,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_db),
) -> TokenResponse:
    tokens = await _login(payload, db)
    await _audit_login(db, tokens)
    set_refresh_cookie(response, tokens.refresh_token)
    return for_client(request, tokens)


async def _login(payload: LoginRequest, db: AsyncSession) -> TokenResponse:
    identity = login_identity.resolve(payload.identifier)
    _ensure_login_allowed(identity.key)

    if identity.kind != "phone":
        admin_result = await db.execute(select(AdminUser).where(AdminUser.email == identity.text))
        admin = admin_result.scalar_one_or_none()
        if admin is not None and await verify_password_async(payload.password, admin.password_hash):
            return await _admin_token_response(db, admin)

    candidates = await login_identity.find_credentials(db, identity)
    matches = [
        credential
        for credential in candidates
        if await verify_password_async(payload.password, credential.password_hash)
    ]
    if len(candidates) > 1 and matches:
        # Only someone who knows a valid password learns the identifier is shared,
        # so the endpoint never reveals which numbers or emails collide. Not a
        # failed attempt: the password was right.
        raise _ambiguous_identifier(identity)
    if len(candidates) == 1 and matches:
        return await _member_token_response(db, matches[0])

    raise _invalid_credentials(identity.key)


@router.post("/admin/login", response_model=TokenResponse)
async def admin_login(
    payload: AdminLoginRequest,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_db),
) -> TokenResponse:
    tokens = await _admin_login(payload, db)
    await _audit_login(db, tokens)
    set_refresh_cookie(response, tokens.refresh_token)
    return for_client(request, tokens)


async def _admin_login(payload: AdminLoginRequest, db: AsyncSession) -> TokenResponse:
    email = payload.email.strip().lower()
    _ensure_login_allowed(email)
    result = await db.execute(select(AdminUser).where(AdminUser.email == email))
    admin = result.scalar_one_or_none()
    if admin is None or not await verify_password_async(payload.password, admin.password_hash):
        raise _invalid_credentials(email)

    return await _admin_token_response(db, admin)


@router.post("/member/login", response_model=TokenResponse)
async def member_login(
    payload: MemberLoginRequest,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_db),
) -> TokenResponse:
    tokens = await _member_login(payload, db)
    await _audit_login(db, tokens)
    set_refresh_cookie(response, tokens.refresh_token)
    return for_client(request, tokens)


async def _member_login(payload: MemberLoginRequest, db: AsyncSession) -> TokenResponse:
    username = payload.username.strip().lower()
    _ensure_login_allowed(username)
    result = await db.execute(
        select(MemberCredential).where(MemberCredential.username == username)
    )
    credential = result.scalar_one_or_none()
    if credential is None or not await verify_password_async(payload.password, credential.password_hash):
        raise _invalid_credentials(username)

    return await _member_token_response(db, credential)


RESET_TOKEN_TTL_MINUTES = 30


def _hash_reset_token(raw_token: str) -> str:
    import hashlib

    return hashlib.sha256(raw_token.encode("utf-8")).hexdigest()


async def _issue_reset_token(
    db: AsyncSession, *, user_type: str, member_id: int | None, admin_id: int | None
) -> str:
    """Mint a single-use reset token, invalidating any earlier unused ones."""
    import secrets

    now = datetime.now(timezone.utc)
    stale = await db.execute(
        select(PasswordResetToken).where(
            PasswordResetToken.user_type == user_type,
            PasswordResetToken.used_at.is_(None),
            PasswordResetToken.expires_at > now,
            (
                PasswordResetToken.member_id == member_id
                if user_type == "member"
                else PasswordResetToken.admin_id == admin_id
            ),
        )
    )
    for row in stale.scalars().all():
        row.used_at = now

    raw_token = secrets.token_urlsafe(32)
    db.add(
        PasswordResetToken(
            user_type=user_type,
            member_id=member_id,
            admin_id=admin_id,
            token_hash=_hash_reset_token(raw_token),
            expires_at=now + timedelta(minutes=RESET_TOKEN_TTL_MINUTES),
        )
    )
    await db.commit()
    return raw_token


def _reset_email_body(identifier: str, reset_url: str) -> str:
    return (
        f"<p>Dear {html.escape(identifier)},</p>"
        "<p>We received a request to reset your account password.</p>"
        f'<p><a href="{reset_url}">{reset_url}</a></p>'
        f"<p>This link is valid for {RESET_TOKEN_TTL_MINUTES} minutes and can be "
        "used only once. If you did not request a reset, you can safely "
        "ignore this email - your current password will keep working.</p>"
        "<hr/>"
        '<p style="color:#6b7280;font-size:12px">This is an automated message '
        "from the উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি member registry.</p>"
    )


@router.get("/media-token", response_model=MediaTokenResponse)
async def media_token(subject: MediaSubject = Depends(get_media_subject)) -> MediaTokenResponse:
    """Issue a short-lived token for loading /uploads files in <img>/<a> tags."""
    return MediaTokenResponse(
        media_token=create_media_token(str(subject.account_id), subject.role),
        expires_in=MEDIA_TOKEN_EXPIRE_MINUTES * 60,
    )


@router.post("/forgot-password", response_model=ResetPasswordOK)
async def forgot_password(
    payload: ForgotPasswordRequest, db: AsyncSession = Depends(get_db)
) -> ResetPasswordOK:
    """Email a password reset link.

    Always responds the same way whether or not the identifier matches an
    account, so the endpoint cannot be used to discover which accounts exist.
    """
    identifier = payload.identifier.strip().lower()
    if not identifier:
        return ResetPasswordOK()
    if reset_request_limiter.check(identifier) is not None:
        # Same silent OK as an unknown identifier: no mail, nothing revealed.
        return ResetPasswordOK()

    admin = (
        await db.execute(select(AdminUser).where(AdminUser.email == identifier))
    ).scalar_one_or_none()
    if admin is not None:
        user_type, member_id, admin_id, to_email = "admin", None, admin.id, admin.email
    else:
        credential = None
        member = None
        identity = login_identity.resolve(identifier)
        if identity.kind == "phone":
            # A mobile number instead: find the member, then their login.
            member = (
                await db.execute(
                    select(Member).where(
                        Member.mobile.in_(mobile_lookup_variants(identity.text))
                    )
                )
            ).scalars().first()
            if member is not None:
                credential = (
                    await db.execute(
                        select(MemberCredential).where(
                            MemberCredential.member_id == member.id
                        )
                    )
                ).scalar_one_or_none()
        else:
            credential = (
                await db.execute(
                    select(MemberCredential).where(MemberCredential.username == identifier)
                )
            ).scalar_one_or_none()
            if credential is not None:
                member = (
                    await db.execute(
                        select(Member).where(Member.id == credential.member_id)
                    )
                ).scalar_one_or_none()
        if credential is None and identity.kind != "phone":
            # Also allow the registered email address, which is the identifier
            # members are most likely to remember if they lost their member ID.
            # Only rows that hold a login count: an old rejected application
            # may share the email, and an ambiguous match resets nothing.
            rows = (
                await db.execute(
                    select(Member, MemberCredential)
                    .join(MemberCredential, MemberCredential.member_id == Member.id)
                    .where(Member.email == identifier)
                    .limit(2)
                )
            ).all()
            if len(rows) == 1:
                member, credential = rows[0]
        elif credential is not None:
            member = (
                await db.execute(select(Member).where(Member.id == credential.member_id))
            ).scalar_one_or_none()
        if credential is None or member is None or not can_reset_password(member):
            # Members without a usable login are treated the same as an
            # unknown identifier.
            user_type, member_id, admin_id, to_email = None, None, None, None
        else:
            user_type, member_id, admin_id, to_email = "member", member.id, None, member.email

    if user_type is not None:
        raw_token = await _issue_reset_token(
            db, user_type=user_type, member_id=member_id, admin_id=admin_id
        )
        reset_url = (
            get_settings().frontend_base_url.rstrip("/") + "/reset-password?token=" + raw_token
        )
        await send_email(
            to=to_email,
            subject="Kaundia Member Registry - Password Reset Request",
            html_body=_reset_email_body(identifier, reset_url),
        )
    return ResetPasswordOK()


@router.post("/reset-password", response_model=ResetPasswordOK)
async def reset_password(
    payload: ResetPasswordRequest, db: AsyncSession = Depends(get_db)
) -> ResetPasswordOK:
    policy_v2 = await is_enabled(db, "password_policy_v2")
    if issue := check_new_password("", payload.new_password, policy_v2=policy_v2):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail={"errors": {"new_password": issue.message}, "code": issue.code},
        )
    if await is_enabled(db, "password_breach_check") and await is_breached(payload.new_password):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail={"errors": {"new_password": BREACHED_MESSAGE}, "code": PASSWORD_BREACHED},
        )

    row = (
        await db.execute(
            select(PasswordResetToken).where(
                PasswordResetToken.token_hash == _hash_reset_token(payload.token),
                PasswordResetToken.used_at.is_(None),
                PasswordResetToken.expires_at > datetime.now(timezone.utc),
            )
        )
    ).scalar_one_or_none()
    if row is None or (row.member_id is None and row.admin_id is None):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired reset link. Please request a new one.",
        )

    if row.user_type == "admin":
        admin = (
            await db.execute(select(AdminUser).where(AdminUser.id == row.admin_id))
        ).scalar_one_or_none()
        if admin is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Account not found"
            )
        admin.password_hash = await hash_password_async(payload.new_password)
        admin.token_version += 1  # revoke every token issued before the reset
        record_audit(
            db,
            actor_admin_id=None,
            action="admin.self_reset_password",
            entity_type="admin_user",
            entity_id=str(admin.id),
            detail="password reset via email link",
        )
    else:
        credential = (
            await db.execute(
                select(MemberCredential).where(MemberCredential.member_id == row.member_id)
            )
        ).scalar_one_or_none()
        if credential is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST, detail="Account not found"
            )
        credential.password_hash = await hash_password_async(payload.new_password)
        credential.must_change_password = False
        credential.token_version += 1  # revoke every token issued before the reset
        record_audit(
            db,
            actor_admin_id=None,
            action="member.self_reset_password",
            entity_type="member",
            entity_id=str(row.member_id),
            detail=f"password reset via email link for {credential.username}",
        )

    row.used_at = datetime.now(timezone.utc)
    await db.commit()
    return ResetPasswordOK()
