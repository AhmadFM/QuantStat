from fastapi import APIRouter, Depends, Query, Request

from app.core.limiter import limiter
from app.core.security import require_api_key
from app.schemas.profiler import ProfilerResponse
from app.services.market_data import get_historical_data, validate_ticker
from app.services.math_engine import calculate_profiler

router = APIRouter(
    prefix="/api/v1/profiler",
    tags=["Module 1: Statistical Profiler"],
    dependencies=[Depends(require_api_key)],  # Semua endpoint router ini butuh X-API-Key
)


@router.get("/{ticker}", response_model=ProfilerResponse)
@limiter.limit("30/minute")
def get_stock_profile(
    request: Request,
    ticker: str,
    period: str = Query(default="1y", description="Periode data: 1mo, 3mo, 6mo, 1y, 2y, 3y, 5y, max"),
):
    clean_ticker = validate_ticker(ticker)
    df = get_historical_data(clean_ticker, period=period)
    return calculate_profiler(clean_ticker, period, df)
