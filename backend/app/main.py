import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded

from app.core.config import settings
from app.core.limiter import limiter
from app.routers import banks, market, profiler, risk

logger = logging.getLogger("quantstat")


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup validation — fails fast in production if secrets are insecure."""
    settings.validate_production_secrets()
    yield


app = FastAPI(
    title=settings.APP_NAME,
    version="0.1.0",
    # Disable all API documentation in production (SR-02 / info-disclosure prevention)
    docs_url="/docs" if not settings.is_production else None,
    redoc_url=None,
    openapi_url="/openapi.json" if not settings.is_production else None,
    lifespan=lifespan,
)

# ── Rate Limiter (terpusat, shared satu instance) ───────────────────────────
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

# ── CORS ────────────────────────────────────────────────────────────────────
# Production: browser-origin hanya dari ALLOWED_ORIGINS env var.
#   APK Android tidak butuh CORS (native HTTP client), tapi Flutter Web butuh.
# Development: regex tambahan untuk semua varian localhost.
if settings.is_production:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,  # diisi dari ALLOWED_ORIGINS di Render dashboard
        allow_credentials=False,
        allow_methods=["GET", "POST"],
        allow_headers=["Content-Type", "X-API-Key"],
    )
else:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_origin_regex=r"^http://(localhost|127\.0\.0\.1|10\.0\.2\.2)(:\d+)?$",
        allow_credentials=True,
        allow_methods=["GET", "POST"],
        allow_headers=["*"],
    )

# ── Routers ─────────────────────────────────────────────────────────────────
app.include_router(banks.router)
app.include_router(market.router)
app.include_router(profiler.router)
app.include_router(risk.router)


# ── Health (tidak butuh API key — dipakai Render untuk health-check probe) ──
@app.get("/health", tags=["System"])
@limiter.limit("30/minute")
async def health_check(request: Request):
    return {
        "status": "ok",
        "app": settings.APP_NAME,
        "env": settings.APP_ENV,
    }


# ── Global Exception Handler (tidak bocorkan stack trace ke client) ──────────
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    logger.exception("Unhandled server error on %s %s", request.method, request.url.path)
    return JSONResponse(
        status_code=500,
        content={"detail": "Terjadi kesalahan internal pada server."},
    )
