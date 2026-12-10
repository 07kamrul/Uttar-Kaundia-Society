import logging
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import APIRouter, FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy import text
from starlette.middleware.gzip import GZipMiddleware
from starlette.types import ASGIApp, Receive, Scope, Send

from app.api.routes import (
    admin,
    admin_today,
    amendments,
    applicant,
    auth,
    session,
    cache_admin,
    committee_registry,
    complaints,
    elections,
    feature_flags,
    fee_payments,
    fee_types,
    finance,
    fund_controls,
    governance,
    helpline,
    installment_payments,
    land_data,
    login_readiness,
    member,
    member_governance,
    member_payments,
    membership_appeal,
    neighbours,
    notices,
    other_fee_verification,
    other_fees,
    payment_accounts,
    petitions,
    phone_fixes,
    plot_boundary_admin,
    plot_map,
    public,
    rbac,
    registers,
    resolution_book,
    roadmap,
    shared_data,
    society_costs,
    submissions,
)
from app.core.config import get_settings
from app.core.security_headers import SecurityHeadersMiddleware
from app.core.timing import TimingMiddleware, install_query_listeners
from app.db.session import engine
from app.services.land_data import LandDataError
from app.services.plot_boundary import ValidationIssue
from app.services.storage import UploadStaticFiles, check_upload_root

settings = get_settings()
logger = logging.getLogger(__name__)

# uvicorn attaches handlers only to its own loggers; without a root handler the
# upload save/serve paths logged by app.services.storage would be dropped, and
# comparing them is how a "file exists but /uploads 404s" report gets diagnosed.
if not logging.root.handlers:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")


@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
    # Uploads are written and served from this exact directory; printing it on
    # startup makes "file saved here, server looking there" mismatches obvious.
    logger.info("[uploads] serving directory: %s", settings.upload_root)
    check_upload_root()
    # A UI origin missing from this list shows up in the browser only as an
    # opaque CORS failure; logging it makes the misconfiguration obvious.
    logger.info("[cors] allowed origins: %s", settings.cors_origins_list)
    # Fail fast when the local land dataset is missing/corrupt — the map
    # feature cannot work without it and a silent empty map hides the fault.
    try:
        from app.services.land_data import get_land_data_provider

        provider = get_land_data_provider()
        logger.info(
            "[land-data] dataset_version=%s, dags=%s",
            provider.dataset_meta().get("dataset_version"),
            (provider.dataset_meta().get("counts") or {}).get("dags"),
        )
    except LandDataError as exc:
        logger.error("[land-data] %s", exc)
        raise
    # Warm the pool so the first request doesn't pay connection setup (remote
    # Postgres handshakes dominate first-hit latency), then release everything
    # cleanly on shutdown so the process exits without dangling connections.
    try:
        async with engine.connect() as connection:
            await connection.execute(text("SELECT 1"))
    except Exception:  # a cold pool must never block startup
        logger.warning("[db] connection pool warm-up failed; continuing startup", exc_info=True)
    try:
        yield
    finally:
        await engine.dispose()


class CorsSafeErrorMiddleware:
    """Catches unhandled exceptions and returns a JSON 500.

    Registering an exception_handler(Exception) is not enough: Starlette wires
    that onto ServerErrorMiddleware, which sits OUTSIDE CORSMiddleware, so the
    500 it produces carries no Access-Control-Allow-Origin and the browser
    reports a misleading CORS failure instead of the real server error. As a
    user middleware this runs inside CORS, so its response keeps the headers
    and the frontend's error handling sees an actual status code."""

    def __init__(self, app: ASGIApp) -> None:
        self.app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return
        try:
            await self.app(scope, receive, send)
        except Exception:
            logger.exception("Unhandled error on %s %s", scope.get("method"), scope.get("path"))
            response = JSONResponse(status_code=500, content={"detail": "Internal server error"})
            await response(scope, receive, send)


API_PREFIX = "/api"
APP_TITLE = "উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি API"
GZIP_MINIMUM_SIZE_BYTES = 1000
GZIP_COMPRESS_LEVEL = 6

# Registration order is significant: earlier routers win on overlapping paths.
API_ROUTERS: tuple[APIRouter, ...] = (
    submissions.router,
    applicant.router,
    auth.router,
    session.router,
    admin.router,
    admin_today.router,
    phone_fixes.router,
    login_readiness.router,
    notices.router,
    member.router,
    neighbours.router,
    rbac.router,
    public.router,
    society_costs.router,
    finance.router,
    roadmap.router,
    resolution_book.router,
    installment_payments.router,
    payment_accounts.router,
    fee_payments.router,
    fee_types.router,
    other_fees.router,
    other_fee_verification.router,
    plot_map.router,
    land_data.router,
    shared_data.router,
    plot_boundary_admin.router,
    member_governance.router,
    membership_appeal.router,
    complaints.router,
    governance.router,
    committee_registry.router,
    elections.router,
    petitions.router,
    fund_controls.router,
    amendments.router,
    registers.router,
    cache_admin.router,
    feature_flags.router,
    member_payments.router,
    helpline.router,
)


def _add_middleware(application: FastAPI) -> None:
    # Added BEFORE CORS so it runs INSIDE it (first-added middleware is outermost
    # here): its error responses must pass back through CORSMiddleware to gain the
    # Access-Control-Allow-* headers, otherwise the browser reports a misleading
    # CORS failure instead of the real 500.
    application.add_middleware(CorsSafeErrorMiddleware)

    application.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # Added after CORS so it wraps it: responses stay CORS-readable while large
    # JSON payloads (profile, submissions) shrink dramatically over the wire.
    # compresslevel 6 is within ~2% of 9 on JSON but several times cheaper to
    # compute, and Starlette only offloads bodies >=128 KiB to a worker thread -
    # everything smaller is compressed inline on the event loop.
    application.add_middleware(GZipMiddleware, minimum_size=GZIP_MINIMUM_SIZE_BYTES, compresslevel=GZIP_COMPRESS_LEVEL)

    # Outermost: times the whole stack and adds a Server-Timing header (db / app
    # split plus query count) so slow endpoints and N+1 patterns are visible in
    # DevTools and in the server log without any extra tooling.
    application.add_middleware(TimingMiddleware)

    # Added last so it is the outermost layer: every response (including CORS
    # preflights and the JSON 500s above) carries the baseline security headers.
    application.add_middleware(SecurityHeadersMiddleware)


async def _validation_issue_handler(request: Request, exc: ValidationIssue) -> JSONResponse:
    """Polygon validation failures are 400s with a machine-readable code the
    clients can translate into inline messages."""
    return JSONResponse(status_code=400, content={"detail": {"code": exc.code, "message": exc.message}})


async def health() -> dict[str, str]:
    return {"status": "ok"}


def create_app() -> FastAPI:
    """Build the FastAPI application: middleware, error handlers, routers, mounts."""
    docs = get_settings().docs_enabled
    application = FastAPI(
        title=APP_TITLE,
        lifespan=lifespan,
        docs_url="/docs" if docs else None,
        redoc_url="/redoc" if docs else None,
        openapi_url="/openapi.json" if docs else None,
    )
    _add_middleware(application)
    application.add_exception_handler(ValidationIssue, _validation_issue_handler)
    for router in API_ROUTERS:
        application.include_router(router, prefix=API_PREFIX)
    application.mount("/uploads", UploadStaticFiles(), name="uploads")
    application.add_api_route("/health", health, methods=["GET"])
    return application


# SQLAlchemy cursor listeners attach to the shared engine, not the app, so they
# are installed once per process rather than once per create_app() call.
install_query_listeners(engine.sync_engine)

app = create_app()
