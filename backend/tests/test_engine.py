from datetime import datetime

import numpy as np
import pandas as pd
import pytest
from fastapi import HTTPException

from app.core.banks import validate_bank_ticker
from app.schemas.risk import RiskSimulationRequest
from app.services.market_data import (
    WIB_TZ,
    _CACHE,
    get_historical_data,
    get_idx_market_status,
    validate_ticker,
)
from app.services.math_engine import calculate_profiler
from app.services.risk_engine import calculate_risk_and_monte_carlo


@pytest.fixture
def sample_df() -> pd.DataFrame:
    """Membuat data historis sintetis 100 hari kerja yang stabil."""
    rng = np.random.default_rng(seed=42)
    dates = pd.bdate_range(start="2025-01-01", periods=100)
    returns = rng.normal(loc=0.001, scale=0.02, size=100)
    closes = 10000 * np.cumprod(1 + returns)
    return pd.DataFrame({"Close": closes, "Return": returns}, index=dates)


def test_validate_ticker_valid():
    assert validate_ticker(" bbca.jk ") == "BBCA.JK"
    assert validate_ticker("BTC-USD") == "BTC-USD"
    assert validate_ticker("^JKSE") == "^JKSE"


def test_validate_ticker_invalid():
    with pytest.raises(HTTPException) as exc:
        validate_ticker("BBCA; DROP TABLE")
    assert exc.value.status_code == 400


def test_validate_bank_ticker_whitelist():
    assert validate_bank_ticker("bbca.jk") == "BBCA.JK"
    assert validate_bank_ticker("ARTO.JK") == "ARTO.JK"
    assert validate_bank_ticker("^JKLQ45") == "^JKLQ45"
    with pytest.raises(HTTPException) as exc:
        validate_bank_ticker("AAPL")
    assert exc.value.status_code == 400


def test_idx_market_status_wib():
    # Senin 10:00 WIB -> OPEN Sesi 1
    code, _ = get_idx_market_status(datetime(2026, 12, 7, 10, 0, tzinfo=WIB_TZ))
    assert code == "OPEN"
    # Senin 12:30 WIB -> BREAK
    code, _ = get_idx_market_status(datetime(2026, 12, 7, 12, 30, tzinfo=WIB_TZ))
    assert code == "BREAK"
    # Sabtu 10:00 WIB -> CLOSED
    code, _ = get_idx_market_status(datetime(2026, 12, 12, 10, 0, tzinfo=WIB_TZ))
    assert code == "CLOSED"


def test_calculate_profiler(sample_df):
    res = calculate_profiler("BBCA.JK", "1y", sample_df)

    assert res.ticker == "BBCA.JK"
    assert res.short_name == "Bank BCA"
    assert res.total_observations == 100
    assert res.last_close == pytest.approx(float(sample_df["Close"].iloc[-1]), rel=1e-2)
    assert res.metrics.daily_volatility > 0
    assert res.normality_test.test_name == "Shapiro-Wilk"
    assert len(res.histogram) == 20
    assert len(res.price_history) == 100
    assert len(res.qq_plot) == 100
    assert res.qq_plot[0].sample_quantile <= res.qq_plot[-1].sample_quantile
    assert len(res.insights) == 4


def test_stale_cache_fallback(monkeypatch, sample_df):
    _CACHE.clear()
    _CACHE[("TEST.JK", "1y")] = (0.0, sample_df)  # Expired TTL (timestamp=0)

    class _BrokenTicker:
        def __init__(self, symbol):
            pass

        def history(self, **kwargs):
            raise RuntimeError("Rate limited")

    monkeypatch.setattr("app.services.market_data.yf.Ticker", _BrokenTicker)
    df = get_historical_data("TEST.JK", period="1y")
    assert len(df) == len(sample_df)
    _CACHE.clear()


def test_calculate_risk_and_monte_carlo(sample_df):
    req = RiskSimulationRequest(
        ticker="BBCA.JK",
        period="1y",
        investment_amount=10_000_000,
        confidence_level=0.95,
        days_ahead=30,
        iterations=500,
    )
    res1 = calculate_risk_and_monte_carlo("BBCA.JK", sample_df, req, seed=42)
    res2 = calculate_risk_and_monte_carlo("BBCA.JK", sample_df, req, seed=42)

    assert res1.var_metrics.cvar_pct >= res1.var_metrics.historical_var_pct
    assert res1.var_metrics.cvar_amount >= res1.var_metrics.historical_var_amount
    assert len(res1.monte_carlo.percentile_bands) == 31
    assert 0.0 <= res1.monte_carlo.probability_of_profit <= 1.0
    assert res1.monte_carlo.worst_case_p5 <= res1.monte_carlo.median_final_price <= res1.monte_carlo.best_case_p95
    assert res1.monte_carlo.median_final_price == res2.monte_carlo.median_final_price
    assert len(res1.insights) == 3
