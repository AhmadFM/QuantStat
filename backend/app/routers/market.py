from fastapi import APIRouter, Depends, Request

from app.core.limiter import limiter
from app.core.security import require_api_key
from app.schemas.market import LiveQuoteResponse
from app.services.market_data import get_live_quote

router = APIRouter(
    prefix="/api/v1/market",
    tags=["Near-Realtime Market Quote"],
    dependencies=[Depends(require_api_key)],
)


@router.get("/quote/{ticker}", response_model=LiveQuoteResponse)
@limiter.limit("60/minute")
def get_asset_quote(request: Request, ticker: str):
    return get_live_quote(ticker)
