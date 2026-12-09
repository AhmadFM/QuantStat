from typing import List
from pydantic import BaseModel


class LiveQuoteResponse(BaseModel):
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool
    last_price: float
    previous_close: float
    change: float
    change_pct: float
    day_high: float
    day_low: float
    volume: int
    sparkline: List[float]
    quote_time_wib: str
    fetched_at_wib: str
    market_status: str
    market_status_label: str
    is_delayed: bool
    data_source: str
