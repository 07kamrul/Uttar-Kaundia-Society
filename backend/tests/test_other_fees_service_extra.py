"""Service-level coverage for app.services.other_fees: catalog discovery,
payment validation branches and history filters."""

from datetime import date, timedelta
from decimal import Decimal

import pytest
from fastapi import HTTPException

from app.models.fee_payment import FeePayment
from app.models.fee_settings import FeeSetting, FeeType
from app.models.picnic_payment import PicnicPayment
from app.schemas.other_fees import OtherFeePaymentIn
from app.services import other_fees
from tests.test_other_fees import _seed_member

pytestmark = [pytest.mark.asyncio, pytest.mark.integration]

TODAY = date.today()
PAST = date(2000, 1, 1)


def _payload(**kwargs) -> OtherFeePaymentIn:
    return OtherFeePaymentIn.model_construct(
        **{"payment_date": TODAY, "amount": None, "additional_heads": None, "additional_people": None,
           "receipt_no": None, "payment_method": None, "note": None, "payment_account_id": None, **kwargs}
    )


async def _raises(coro) -> HTTPException:
    with pytest.raises(HTTPException) as exc:
        await coro
    return exc.value


async def test_catalog_lists_fixed_and_variable_catalog_types(db_session) -> None:
    # Arrange
    member = await _seed_member(db_session, "cat@example.com")
    db_session.add_all(
        [
            FeeType(key="gate_fee", label_bn="গেট", label_en="Gate", calculation_type="fixed", is_pay_once=True),
            FeeType(key="gift_fee", label_bn="উপহার", label_en="Gift", calculation_type="variable"),
            FeeType(key="norate_fee", label_bn="x", label_en="x", calculation_type="fixed"),
            FeeType(key="picnic_fee", label_bn="x", label_en="x", calculation_type="head_additional"),
            FeeSetting(key="gate_fee", value=300, start_date=PAST),
            FeeSetting(key="fee_picnic_amount", value=1, start_date=PAST),
            FeeSetting(key="fee_parking_amount", value=50, start_date=PAST),
        ]
    )
    await db_session.commit()

    # Act
    types = {t["key"]: t for t in await other_fees.resolve_other_fee_types(db_session, TODAY, member, verify=True)}

    # Assert
    assert types["gate_fee"]["amount"] == 300
    assert types["gate_fee"]["already_paid"] is False
    assert types["gift_fee"]["calculation"] == "variable"
    assert types["parking"]["amount"] == 50
    assert "norate_fee" not in types
    assert "picnic_fee" not in types
    assert types["picnic"]["head_fee"] is None
    assert types["admission"]["already_paid"] is True


async def test_installment_type_is_not_payable_here(db_session) -> None:
    member = await _seed_member(db_session, "inst@example.com")
    exc = await _raises(other_fees.create_other_fee_payment(db_session, member, _payload(fee_type="installment")))
    assert exc.status_code == 422
    assert exc.detail["code"] == "INSTALLMENT_NOT_PAYABLE_HERE"


async def test_future_payment_date_is_rejected(db_session) -> None:
    member = await _seed_member(db_session, "future@example.com")
    payload = _payload(fee_type="donation", payment_date=TODAY + timedelta(days=1))
    exc = await _raises(other_fees.create_other_fee_payment(db_session, member, payload))
    assert exc.status_code == 422
    assert exc.detail == "Payment date cannot be in the future."


async def test_admission_without_rate_conflicts(db_session) -> None:
    # Arrange: conftest seeds admission_fee from 2000; pay before that date.
    member = await _seed_member(db_session, "adm@example.com")
    db_session.expunge(member)
    member.admission_fee = None  # detached, in-memory only: column is NOT NULL
    payload = _payload(fee_type="admission", payment_date=date(1999, 1, 1))

    # Act
    exc = await _raises(other_fees.create_other_fee_payment(db_session, member, payload))

    # Assert
    assert exc.status_code == 409
    assert exc.detail["code"] == "RATE_NOT_CONFIGURED"


async def test_admission_payment_uses_configured_rate(db_session) -> None:
    member = await _seed_member(db_session, "adm2@example.com")
    db_session.expunge(member)
    member.admission_fee = None  # detached, in-memory only: column is NOT NULL
    payment = await other_fees.create_other_fee_payment(db_session, member, _payload(fee_type="admission"))
    assert payment.fee_type == "admission"
    assert payment.amount == Decimal("500")


async def test_pay_once_catalog_fee_already_paid_conflicts_with_verify(db_session, monkeypatch) -> None:
    # Arrange
    member = await _seed_member(db_session, "once@example.com")
    db_session.add(FeeType(key="gate_fee", label_bn="x", label_en="x", calculation_type="fixed", is_pay_once=True))
    await db_session.commit()

    async def _paid(*_args) -> bool:
        return True

    monkeypatch.setattr(other_fees.verification, "has_live_fee_payment", _paid)

    # Act
    exc = await _raises(other_fees.create_other_fee_payment(db_session, member, _payload(fee_type="gate_fee"), verify=True))

    # Assert
    assert exc.status_code == 409
    assert exc.detail["code"] == "FEE_ALREADY_PAID"


async def test_fixed_catalog_fee_without_rate_conflicts(db_session) -> None:
    member = await _seed_member(db_session, "norate@example.com")
    db_session.add(FeeType(key="gate_fee", label_bn="x", label_en="x", calculation_type="fixed"))
    await db_session.commit()
    exc = await _raises(other_fees.create_other_fee_payment(db_session, member, _payload(fee_type="gate_fee")))
    assert exc.status_code == 409
    assert exc.detail["code"] == "RATE_NOT_CONFIGURED"


@pytest.mark.parametrize(
    ("amount", "code"),
    [
        (None, "AMOUNT_REQUIRED"),
        (Decimal("0"), "AMOUNT_REQUIRED"),
        (Decimal("99999999"), "AMOUNT_TOO_LARGE"),
        (Decimal("5"), "AMOUNT_BELOW_MINIMUM"),
        (Decimal("500"), "AMOUNT_ABOVE_MAXIMUM"),
    ],
)
async def test_variable_amount_validation(db_session, amount, code) -> None:
    # Arrange
    member = await _seed_member(db_session, f"var{code}{amount}@example.com")
    db_session.add_all(
        [
            FeeSetting(key="donation_min", value=10, start_date=PAST),
            FeeSetting(key="donation_max", value=100, start_date=PAST),
        ]
    )
    await db_session.commit()

    # Act
    exc = await _raises(
        other_fees.create_other_fee_payment(db_session, member, _payload(fee_type="donation", amount=amount))
    )

    # Assert
    assert exc.status_code == 422
    assert exc.detail["code"] == code


async def test_history_filters_by_type_and_dates(db_session) -> None:
    # Arrange
    member = await _seed_member(db_session, "hist@example.com")
    db_session.add_all(
        [
            FeePayment(member_id=member.id, fee_type="donation", amount=Decimal("10"), payment_date=date(2024, 1, 1)),
            FeePayment(member_id=member.id, fee_type="donation", amount=Decimal("20"), payment_date=date(2024, 6, 1)),
            PicnicPayment(
                member_id=member.id, head_price=1, additional_price=0, additional_count=0, total=1,
                payment_date=date(2024, 3, 1),
            ),
        ]
    )
    await db_session.commit()

    # Act
    donations = await other_fees.other_fee_history(
        db_session, member_id=member.id, fee_type="donation", date_from=date(2024, 2, 1), date_to=date(2024, 12, 31)
    )
    picnics = await other_fees.other_fee_history(db_session, fee_type="picnic", page=0, page_size=1000)

    # Assert
    assert donations["total"] == 1
    assert donations["items"][0]["amount"] == 20
    assert picnics["total"] == 1
    assert picnics["page"] == 1
    assert picnics["page_size"] == other_fees.HISTORY_MAX_PAGE_SIZE
    assert picnics["items"][0]["source"] == "picnic_payment"
