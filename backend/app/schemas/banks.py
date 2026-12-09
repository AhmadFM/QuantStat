from typing import List
from pydantic import BaseModel


class BankInfo(BaseModel):
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool


class BankListResponse(BaseModel):
    total_banks: int
    total_benchmarks: int
    risk_free_rate: float
    assets: List[BankInfo]


class SectorBankSummary(BaseModel):
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool
    last_close: float
    daily_change_pct: float
    annualized_return: float
    annualized_volatility: float
    sharpe_ratio: float
    historical_var_95_pct: float
    data_as_of: str


class SectorOverviewResponse(BaseModel):
    period: str
    risk_free_rate: float
    total_loaded: int
    market_status: str
    market_status_label: str
    generated_at: str
    items: List[SectorBankSummary]
    disclaimer: str
