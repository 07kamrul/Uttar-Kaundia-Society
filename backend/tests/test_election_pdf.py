"""Unit tests for the election result sheet PDF (app/services/election_pdf.py)."""

from datetime import date

import pytest

from app.services.election_pdf import (
    ResultRow,
    ResultSheetData,
    bn_date,
    bn_digits,
    build_result_sheet_pdf,
)

pytestmark = pytest.mark.unit


def _sheet(*, confirmed: bool = True, tie: bool = False) -> ResultSheetData:
    return ResultSheetData(
        org_name="উত্তর কাউন্দিয়া সোসাইটি",
        election_title="কমিটি নির্বাচন ২০২৬",
        generated_at_label="০১ জানুয়ারি ২০২৬",
        nomination_window="০১–০৭ ডিসেম্বর",
        voting_window="১০–১৫ ডিসেম্বর",
        confirmed=confirmed,
        confirmed_at_label="১৬ ডিসেম্বর ২০২৬" if confirmed else None,
        eligible_voters=120,
        rows=(
            ResultRow(
                post_key="president",
                post_label="সভাপতি",
                candidates=(
                    {"name": "ক্যান্ডিডেট ক", "votes": 42, "winner": not tie},
                    {"name": "ক্যান্ডিডেট খ", "votes": 42 if tie else 17, "winner": False},
                ),
                votes_total=59,
                winner_name=None if tie else "ক্যান্ডিডেট ক",
                tie=tie,
            ),
        ),
    )


def test_bn_digits_translates_ascii_digits():
    assert bn_digits(42) == "৪২"
    assert bn_digits("0123456789") == "০১২৩৪৫৬৭৮৯"
    assert bn_digits(0) == "০"


def test_bn_date_formats_bengali_and_none_is_em_dash():
    assert bn_date(None) == "—"
    rendered = bn_date(date(2026, 1, 15))
    assert "২০২৬" in rendered
    assert "১৫" in rendered


def test_build_result_sheet_pdf_confirmed_branch():
    pdf_bytes = build_result_sheet_pdf(_sheet(confirmed=True))
    assert pdf_bytes.startswith(b"%PDF")
    assert len(pdf_bytes) > 500


def test_build_result_sheet_pdf_unconfirmed_branch():
    pdf_bytes = build_result_sheet_pdf(_sheet(confirmed=False))
    assert pdf_bytes.startswith(b"%PDF")


def test_build_result_sheet_pdf_tie_row_renders():
    pdf_bytes = build_result_sheet_pdf(_sheet(confirmed=True, tie=True))
    assert pdf_bytes.startswith(b"%PDF")
