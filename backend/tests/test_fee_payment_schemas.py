"""Unit tests for the fee payment request schema validators."""

from datetime import date
from decimal import Decimal

import pytest
from pydantic import ValidationError

from app.schemas.fee_payment import FeePaymentIn


def _payload(**overrides) -> dict:
    return {
        "fee_type": "donation",
        "amount": "250.00",
        "payment_date": date(2026, 1, 1),
        **overrides,
    }


@pytest.mark.unit
def test_accepts_known_fee_type_and_valid_amount() -> None:
    parsed = FeePaymentIn(**_payload())

    assert parsed.fee_type == "donation"
    assert parsed.amount == Decimal("250.00")


@pytest.mark.unit
def test_rejects_unknown_fee_type() -> None:
    with pytest.raises(ValidationError) as exc:
        FeePaymentIn(**_payload(fee_type="bribe"))

    assert "Unknown fee type" in str(exc.value)


@pytest.mark.unit
def test_accepts_amount_at_upper_bound() -> None:
    parsed = FeePaymentIn(**_payload(amount="10000000"))

    assert parsed.amount == Decimal(10000000)


@pytest.mark.unit
def test_rejects_unreasonably_large_amount() -> None:
    with pytest.raises(ValidationError) as exc:
        FeePaymentIn(**_payload(amount="10000000.01"))

    assert "Amount is unreasonably large" in str(exc.value)


@pytest.mark.unit
@pytest.mark.parametrize("amount", ["0", "-5"])
def test_rejects_non_positive_amount(amount: str) -> None:
    with pytest.raises(ValidationError):
        FeePaymentIn(**_payload(amount=amount))


@pytest.mark.unit
def test_rejects_more_than_two_decimal_places() -> None:
    with pytest.raises(ValidationError):
        FeePaymentIn(**_payload(amount="1.234"))


@pytest.mark.unit
def test_rejects_overlong_note() -> None:
    with pytest.raises(ValidationError):
        FeePaymentIn(**_payload(note="x" * 501))
