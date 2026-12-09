from typing import List
from pydantic import BaseModel

from app.schemas.common import InsightItem


class DescriptiveMetrics(BaseModel):
    mean_daily_return: float
    annualized_return: float
    daily_volatility: float
    annualized_volatility: float
    sharpe_ratio: float
    skewness: float
    kurtosis: float
    min_return: float
    max_return: float
    q1_return: float
    median_return: float
    q3_return: float


class NormalityTestResult(BaseModel):
    test_name: str
    statistic: float
    p_value: float
    is_normal: bool
    interpretation: str


class HistogramBin(BaseModel):
    bin_center: float
    frequency: int
    normal_pdf: float


class PricePoint(BaseModel):
    date: str
    close: float


class QQPoint(BaseModel):
    theoretical_quantile: float
    sample_quantile: float


class ProfilerResponse(BaseModel):
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool
    period: str
    total_observations: int
    last_close: float
    risk_free_rate: float
    data_as_of: str
    generated_at: str
    metrics: DescriptiveMetrics
    normality_test: NormalityTestResult
    histogram: List[HistogramBin]
    price_history: List[PricePoint]
    qq_plot: List[QQPoint]
    insights: List[InsightItem]
    disclaimer: str
