from fastapi import APIRouter, Request

from app.core.limiter import limiter
from app.schemas.risk import RiskSimulationRequest, RiskSimulationResponse
from app.services.market_data import get_historical_data, validate_ticker
from app.services.risk_engine import calculate_risk_and_monte_carlo

router = APIRouter(prefix="/api/v1/risk", tags=["Module 2: Risk & Monte Carlo"])


@router.post("/simulate", response_model=RiskSimulationResponse)
@limiter.limit("15/minute")
def simulate_risk(request: Request, payload: RiskSimulationRequest):
    clean_ticker = validate_ticker(payload.ticker)
    df = get_historical_data(clean_ticker, period=payload.period)
    return calculate_risk_and_monte_carlo(clean_ticker, df, payload)