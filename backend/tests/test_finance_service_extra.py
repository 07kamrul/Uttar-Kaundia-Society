"""Extra coverage for app/services/finance.py: money formatting, period labels
and resolution, aggregation (breakdowns, series, previous period), cached
summary status and reference numbering."""

from datetime import date, timedelta
from decimal import Decimal

import pytest

from app.models.config_list_item import ConfigListItem
from app.models.financial_transaction import FinancialTransaction
from app.services import finance as svc

pytestmark = pytest.mark.asyncio


@pytest.fixture(autouse=True)
def _clear_summary_cache():
    svc.invalidate_summary_cache()
    yield
    svc.invalidate_summary_cache()


# ---------------------------------------------------------------------------
# Pure helpers
# ---------------------------------------------------------------------------


@pytest.mark.unit
@pytest.mark.parametrize(
    "value, expected",
    [
        (0, "0.00"),
        (999, "999.00"),
        (1250000, "12,50,000.00"),
        pytest.param("123456789.5", "12,34,56,789.50", marks=pytest.mark.xfail(
            reason="BUG: format_taka truncates paisa - int(cents) of a fractional divmod remainder is 0",
            strict=True)),
        pytest.param(Decimal("-4500.25"), "-4,500.25", marks=pytest.mark.xfail(
            reason="BUG: format_taka truncates paisa - int(cents) of a fractional divmod remainder is 0",
            strict=True)),
        (10000, "10,000.00"),
    ],
)
def test_format_taka_uses_lakh_crore_grouping(value, expected):
    assert svc.format_taka(value) == expected


@pytest.mark.unit
@pytest.mark.parametrize(
    "period_type, start, end, expected",
    [
        ("all", None, None, "সর্বমোট (সব সময়)"),
        ("year", date(2026, 1, 1), date(2026, 5, 1), "2026"),
        ("year", None, None, ""),
        ("month", None, date(2026, 5, 1), ""),
        ("month", date(2026, 3, 1), date(2026, 3, 15), "মার্চ 2026"),
        ("custom", date(2026, 1, 2), date(2026, 2, 3), "02/01/2026 – 03/02/2026"),
    ],
)
def test_period_label_covers_every_period_type(period_type, start, end, expected):
    assert svc.period_label(period_type, start, end) == expected


@pytest.mark.unit
def test_resolve_period_all_has_no_bounds():
    resolved = svc.resolve_period("all")

    assert (resolved.start, resolved.end, resolved.prev_start, resolved.prev_end) == (None, None, None, None)
    assert resolved.granularity == "year"


@pytest.mark.unit
def test_resolve_period_month_compares_with_same_span_of_previous_month():
    resolved = svc.resolve_period("month", today=date(2026, 3, 31))

    assert resolved.start == date(2026, 3, 1)
    assert resolved.end == date(2026, 3, 31)
    assert resolved.prev_start == date(2026, 2, 1)
    assert resolved.prev_end == date(2026, 2, 28)  # clamped to end of February
    assert resolved.granularity == "month"


@pytest.mark.unit
def test_resolve_period_year_compares_with_previous_year_to_date():
    resolved = svc.resolve_period("year", today=date(2026, 6, 15))

    assert resolved.start == date(2026, 1, 1)
    assert resolved.prev_start == date(2025, 1, 1)
    assert resolved.prev_end == date(2025, 6, 15)
    assert resolved.granularity == "year"


@pytest.mark.unit
def test_resolve_period_custom_previous_window_has_equal_length():
    resolved = svc.resolve_period("custom", date(2026, 3, 1), date(2026, 3, 10))

    assert resolved.prev_end == date(2026, 2, 28)
    assert resolved.prev_start == date(2026, 2, 19)
    assert resolved.granularity == "month"


@pytest.mark.unit
def test_resolve_period_custom_longer_than_two_years_uses_yearly_buckets():
    resolved = svc.resolve_period("custom", date(2020, 1, 1), date(2026, 1, 1))

    assert resolved.granularity == "year"


@pytest.mark.unit
@pytest.mark.parametrize("year, month, days", [(2024, 2, 29), (2026, 2, 28), (2026, 12, 31), (2026, 4, 30)])
def test_days_in_month_handles_leap_years(year, month, days):
    assert svc.days_in_month(year, month) == days


# ---------------------------------------------------------------------------
# Aggregation against the test database
# ---------------------------------------------------------------------------


async def _category(db_session, list_name: str, label: str) -> ConfigListItem:
    item = ConfigListItem(category=list_name, value=label, label=label, sort_order=0)
    db_session.add(item)
    await db_session.commit()
    await db_session.refresh(item)
    return item


async def _txn(
    db_session,
    *,
    txn_date: date,
    txn_type: str,
    amount: str,
    category_id: int | None = None,
    status: str = "approved",
    is_active: int = 1,
    reference_no: str | None = None,
) -> FinancialTransaction:
    txn = FinancialTransaction(
        txn_date=txn_date,
        type=txn_type,
        category_id=category_id,
        amount=Decimal(amount),
        description="test",
        status=status,
        is_active=is_active,
        reference_no=reference_no,
    )
    db_session.add(txn)
    await db_session.commit()
    await db_session.refresh(txn)
    return txn


@pytest.mark.integration
async def test_build_summary_custom_period_totals_breakdowns_and_previous(db_session):
    # Arrange
    dues = await _category(db_session, "finance_income_category", "চাঁদা")
    power = await _category(db_session, "finance_expense_category", "বিদ্যুৎ বিল")
    await _txn(db_session, txn_date=date(2026, 3, 5), txn_type="income", amount="3000", category_id=dues.id)
    await _txn(db_session, txn_date=date(2026, 3, 6), txn_type="income", amount="1000")  # uncategorised
    await _txn(db_session, txn_date=date(2026, 3, 7), txn_type="expense", amount="500", category_id=power.id)
    await _txn(db_session, txn_date=date(2026, 2, 25), txn_type="income", amount="200", category_id=dues.id)
    await _txn(db_session, txn_date=date(2026, 3, 8), txn_type="income", amount="999", status="pending")
    await _txn(db_session, txn_date=date(2026, 3, 9), txn_type="income", amount="999", is_active=0)

    # Act
    summary = await svc.build_summary(db_session, "custom", date(2026, 3, 1), date(2026, 3, 31))

    # Assert
    assert summary["totals"] == {"income": "4000.00", "expense": "500.00", "net": "3500.00"}
    assert summary["balance"] == "3700.00"
    assert summary["previous"] == {"income": "200.00", "expense": "0.00", "net": "200.00"}
    assert summary["income_by_category"] == [
        {"category_id": dues.id, "category": "চাঁদা", "amount": "3000.00", "share": "75.00"},
        {"category_id": None, "category": "অন্যান্য", "amount": "1000.00", "share": "25.00"},
    ]
    assert summary["expense_by_category"][0]["share"] == "100.00"
    assert summary["previous_income_by_category"][0]["amount"] == "200.00"
    assert summary["previous_expense_by_category"] == []
    assert summary["transaction_count"] == 3
    assert summary["granularity"] == "month"
    labels = [point["label"] for point in summary["series"]]
    assert "2026-03" in labels
    march = next(point for point in summary["series"] if point["label"] == "2026-03")
    assert march == {"label": "2026-03", "income": "4000.00", "expense": "500.00", "net": "3500.00"}


@pytest.mark.integration
async def test_build_summary_all_time_uses_yearly_series_and_no_previous(db_session):
    # Arrange
    this_year = date.today().year
    await _txn(db_session, txn_date=date(this_year, 1, 2), txn_type="income", amount="700")
    await _txn(db_session, txn_date=date(this_year, 1, 3), txn_type="expense", amount="200")

    # Act
    summary = await svc.build_summary(db_session, "all")

    # Assert
    assert summary["previous"] is None
    assert summary["granularity"] == "year"
    assert len(summary["series"]) == 6
    assert summary["series"][-1] == {
        "label": str(this_year),
        "income": "700.00",
        "expense": "200.00",
        "net": "500.00",
    }
    assert summary["last_updated"] is not None


@pytest.mark.integration
async def test_build_summary_long_custom_period_series_starts_at_period_start(db_session):
    # Arrange
    start = date.today().replace(day=1) - timedelta(days=365 * 3)

    # Act
    summary = await svc.build_summary(db_session, "custom", start, date.today())

    # Assert
    assert summary["granularity"] == "year"
    assert summary["totals"]["income"] == "0.00"
    assert summary["income_by_category"] == []


@pytest.mark.integration
async def test_build_summary_custom_series_extends_back_to_period_start(db_session):
    # Arrange: 18 months back -> still monthly, but older than the default 12-month window.
    today = date.today()
    start = (today.replace(day=1) - timedelta(days=540)).replace(day=1)

    # Act
    summary = await svc.build_summary(db_session, "custom", start, today)

    # Assert
    assert summary["granularity"] == "month"
    assert summary["series"][0]["label"] == f"{start.year:04d}-{start.month:02d}"


@pytest.mark.integration
async def test_get_summary_with_status_reports_hit_on_second_call(db_session):
    first_payload, first_hit = await svc.get_summary_with_status(db_session, "month")
    second_payload = await svc.get_summary(db_session, "month")
    _, second_hit = await svc.get_summary_with_status(db_session, "month")

    assert first_hit is False
    assert second_hit is True
    assert first_payload == second_payload


@pytest.mark.integration
async def test_balance_all_time_nets_approved_rows(db_session):
    await _txn(db_session, txn_date=date(2025, 1, 1), txn_type="income", amount="100.50")
    await _txn(db_session, txn_date=date(2025, 1, 2), txn_type="expense", amount="40.25")

    assert await svc.balance_all_time(db_session) == Decimal("60.25")


@pytest.mark.integration
async def test_next_reference_no_ignores_foreign_suffixes_and_other_years(db_session):
    await _txn(db_session, txn_date=date(2026, 1, 1), txn_type="income", amount="1", reference_no="FT-2026-0007")
    await _txn(db_session, txn_date=date(2026, 1, 1), txn_type="income", amount="1", reference_no="FT-2026-ABC")
    await _txn(db_session, txn_date=date(2025, 1, 1), txn_type="income", amount="1", reference_no="FT-2025-0042")

    assert await svc.next_reference_no(db_session, date(2026, 5, 1)) == "FT-2026-0008"
    assert await svc.next_reference_no(db_session, date(2027, 1, 1)) == "FT-2027-0001"
