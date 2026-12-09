"""Feature-flag registry (UX simplification rollout).

Flags let a change ship hidden first and be deleted one release later. The
registry below is the source of truth for which keys exist and their default;
the ``feature_flags`` table only stores admin overrides. Unknown keys are
rejected so a typo can never silently read as "off".
"""

from collections.abc import Iterable
from dataclasses import dataclass

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.feature_flag import FeatureFlag


@dataclass(frozen=True)
class FlagDef:
    key: str
    default: bool
    description: str


_FLAGS = (
    FlagDef("reg_occupation_optional", True, "Occupation optional at registration (R2)"),
    FlagDef("reg_hide_nationality", True, "Nationality hidden unless 'other country' ticked (R3)"),
    FlagDef("reg_road_optional", True, "Road optional in addresses (R4)"),
    FlagDef(
        "reg_dag_unknown",
        True,
        "Allow 'I don't know my dag' — admin completes before approval (R5)",
    ),
    FlagDef("reg_add_property_button", True, "'+ add property' instead of count stepper (R6)"),
    FlagDef(
        "reg_min_one_proof",
        True,
        "At least one ownership proof instead of one file per ticked doc (R7)",
    ),
    FlagDef(
        "reg_abroad_address",
        True,
        "'I live abroad' toggle for the current address at registration",
    ),
    FlagDef(
        "reg_simplified_ui",
        True,
        "Simplified registration UI: step header, DOB selects, payment cards, success screen",
    ),
    FlagDef("password_policy_v2", True, "Min 8 chars + common-password blocklist, no forced digit (R8)"),
    FlagDef(
        "password_breach_check",
        False,
        "Reject new passwords found in public breaches (HIBP k-anonymity range API)",
    ),
    FlagDef("nav_merged_entries", True, "Merged member/admin menu entries (R9)"),
    FlagDef("nav_advanced_section", True, "Technical screens under Settings › Advanced (R10)"),
    FlagDef(
        "pay_merged_page",
        True,
        "One merged member payments page (installments, other fees, cost shares)",
    ),
    FlagDef(
        "nav_five_areas",
        True,
        "Five-area member navigation, 'my status' home, language switch in header",
    ),
    FlagDef("map_wizard", True, "Plot map wizard: step header, tile gate, layers sheet and legend v2 (Batch 4)"),
    FlagDef(
        "admin_console",
        True,
        "Admin 'today's work' landing, merged applications queue, search UI, notices + events "
        "page, phone-fix page and canned reject reasons (Batch 5)",
    ),
    FlagDef(
        "admin_bulk_verify",
        True,
        "Bulk approve on payment verifications; the bulk endpoint answers 404 while off (Batch 5)",
    ),
    FlagDef(
        "fee_wizard",
        True,
        "Fee-rate wizard at the top of fee settings; history and calculator move to Advanced (Batch 5)",
    ),
    FlagDef(
        "login_by_phone",
        True,
        "Deprecated: mobile/email login is now always on; the flag no longer changes behaviour (Batch 6)",
    ),
    FlagDef(
        "ui_a11y_v2",
        True,
        "Accessibility v2: 16 px body text, text-size setting, 48 px targets, plain dialogs (Batch 7)",
    ),
    FlagDef(
        "data_saver",
        True,
        "Data-saver setting: map tile gate and tap-to-load images (Batch 7)",
    ),
    FlagDef(
        "net_status_banner",
        True,
        "Offline / slow-network banner (Batch 7)",
    ),
    FlagDef(
        "pay_verify_other_fees",
        False,
        "Other-fee and picnic payments wait for committee verification (Batch 2b)",
    ),

)

FEATURE_FLAGS: dict[str, FlagDef] = {flag.key: flag for flag in _FLAGS}


async def load_overrides(db: AsyncSession) -> dict[str, FeatureFlag]:
    rows = (await db.execute(select(FeatureFlag))).scalars().all()
    return {row.key: row for row in rows}


async def is_enabled(db: AsyncSession, key: str) -> bool:
    """DB override if present, else the registry default. Unknown key -> KeyError."""
    flag = FEATURE_FLAGS[key]
    override = await db.get(FeatureFlag, key)
    return flag.default if override is None else bool(override.enabled)


async def enabled_flags(db: AsyncSession, keys: Iterable[str]) -> dict[str, bool]:
    """Resolve several flags in one query instead of one round-trip per key.
    Same semantics as ``is_enabled``: unknown key -> KeyError."""
    wanted = tuple(keys)
    defaults = {key: FEATURE_FLAGS[key].default for key in wanted}
    rows = await db.execute(select(FeatureFlag).where(FeatureFlag.key.in_(wanted)))
    overrides = {row.key: bool(row.enabled) for row in rows.scalars()}
    return {**defaults, **overrides}
