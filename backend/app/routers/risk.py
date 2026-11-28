from fastapi import APIRouter, Request
from slowapi import Limiter
from slowapi.util import get_remote_address

from app.schemas.risk import RiskSimulationRequest, RiskSimulationResponse
from app.services.market_data import get_historical_data, validate_ticker
from app.services.risk_engine import calculate_risk_and_monte_carlo

router = APIRouter(prefix="/api/v1/risk", tags=["Module 2: Risk & Monte Carlo"])
limiter = Limiter(key_func=get_remote_address)


@router.post("/simulate", response_model=RiskSimulationResponse)
@limiter.limit("15/minute")
async def simulate_risk(request: Request, payload: RiskSimulationRequest):
    clean_ticker = validate_ticker(payload.ticker)
    df = get_historical_data(clean_ticker, period=payload.period)
    return calculate_risk_and_monte_carlo(clean_ticker, df, payload)