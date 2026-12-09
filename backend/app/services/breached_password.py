"""Reject passwords that appear in public data breaches (NIST SP 800-63B 5.1.1.2).

Uses the Have I Been Pwned range API with k-anonymity: only the first five hex
characters of the password's SHA-1 leave the server, and the match against the
returned suffixes happens locally. ``Add-Padding`` hides the true response size.

The check fails open: if the service is slow or down, the password is accepted
(and a warning logged) so a third-party outage never blocks password changes.
Enabled by the ``password_breach_check`` feature flag (off by default).
"""

import hashlib
import logging

import httpx

logger = logging.getLogger(__name__)

PASSWORD_BREACHED = "PASSWORD_BREACHED"
BREACHED_MESSAGE = "This password has appeared in a data breach. Choose a different one."

_RANGE_URL = "https://api.pwnedpasswords.com/range/{prefix}"
_PREFIX_LENGTH = 5
_TIMEOUT_SECONDS = 3.0


async def _fetch_range(prefix: str) -> str:
    async with httpx.AsyncClient(timeout=_TIMEOUT_SECONDS) as client:
        response = await client.get(
            _RANGE_URL.format(prefix=prefix),
            headers={"Add-Padding": "true", "User-Agent": "member-registry-password-check"},
        )
        response.raise_for_status()
        return response.text


async def is_breached(password: str) -> bool:
    digest = hashlib.sha1(password.encode("utf-8"), usedforsecurity=False).hexdigest().upper()
    prefix, suffix = digest[:_PREFIX_LENGTH], digest[_PREFIX_LENGTH:]
    try:
        body = await _fetch_range(prefix)
    except httpx.HTTPError as exc:
        logger.warning("Breached-password check unavailable, skipping: %s", type(exc).__name__)
        return False
    for line in body.splitlines():
        candidate, _, count = line.partition(":")
        if candidate.strip() == suffix and count.strip() not in ("", "0"):
            return True
    return False
