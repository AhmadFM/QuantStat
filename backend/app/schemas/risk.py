from typing import List
from pydantic import BaseModel, Field

from app.schemas.common import InsightItem


class RiskSimulationRequest(BaseModel):
    ticker: str = Field(..., examples=["BBCA.JK"])
    period: str = Field(default="1y", description="1mo, 3mo, 6mo, 1y, 2y, 3y, 5y, max")
    investment_amount: float = Field(default=10_000_000, gt=0, le=1_000_000_000_000)
    confidence_level: float = Field(default=0.95, ge=0.80, le=0.99)
    days_ahead: int = Field(default=30, ge=5, le=252)
    iterations: int = Field(default=1000, ge=100, le=2000)


class VaRMetrics(BaseModel):
    confidence_level: float
    historical_var_pct: float
    historical_var_amount: float
    parametric_var_pct: float
    parametric_var_amount: float
    cvar_pct: float
    cvar_amount: float


class PercentileBand(BaseModel):
    day: int
    p5: float
    p50: float
    p95: float


class MonteCarloSummary(BaseModel):
    last_close: float
    days_ahead: int
    iterations: int
    expected_final_price: float
    median_final_price: float
    worst_case_p5: float
    best_case_p95: float
    probability_of_profit: float
    percentile_bands: List[PercentileBand]


class RiskSimulationResponse(BaseModel):
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool
    period: str
    investment_amount: float
    data_as_of: str
    generated_at: str
    var_metrics: VaRMetrics
    monte_carlo: MonteCarloSummary
    insights: List[InsightItem]
    disclaimer: str
