from unittest.mock import patch

import numpy as np
import pandas as pd
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)

# Dev fallback key — harus cocok dengan default di config.py
VALID_HEADERS = {"X-API-Key": "dev-insecure-key-change-me"}


def _mock_df() -> pd.DataFrame:
    rng = np.random.default_rng(seed=7)
    dates = pd.bdate_range(start="2025-01-01", periods=60)
    returns = rng.normal(loc=0.0005, scale=0.015, size=60)
    closes = 5000 * np.cumprod(1 + returns)
    return pd.DataFrame({"Close": closes, "Return": returns}, index=dates)


def _mock_quote() -> dict:
    return {
        "ticker": "BBCA.JK",
        "short_name": "Bank BCA",
        "company_name": "PT Bank Central Asia Tbk",
        "category": "Swasta Nasional",
        "is_benchmark": False,
        "last_price": 9850.0,
        "previous_close": 9750.0,
        "change": 100.0,
        "change_pct": 0.010256,
        "day_high": 9900.0,
        "day_low": 9725.0,
        "volume": 45000000,
        "sparkline": [9750.0, 9800.0, 9825.0, 9850.0],
        "quote_time_wib": "2026-12-09 11:00 WIB",
        "fetched_at_wib": "2026-12-09 11:05 WIB",
        "market_status": "OPEN",
        "market_status_label": "Bursa BEI Buka (Sesi 1)",
        "is_delayed": True,
        "data_source": "Yahoo Finance (Near-Realtime, estimasi delay ±10–15 menit)",
    }


# ── Health (tidak butuh API key) ─────────────────────────────────────────────

def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


# ── Bank Catalog & Sector Overview ──────────────────────────────────────────

def test_banks_catalog_endpoint():
    response = client.get("/api/v1/banks", headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["total_banks"] == 29
    assert body["total_benchmarks"] == 3
    assert len(body["assets"]) == 32
    assert any(a["ticker"] == "BBCA.JK" and a["short_name"] == "Bank BCA" for a in body["assets"])
    assert any(a["ticker"] == "^JKII" and a["is_benchmark"] is True for a in body["assets"])


def test_banks_catalog_requires_api_key():
    response = client.get("/api/v1/banks")
    assert response.status_code == 403


@patch("app.routers.banks.get_sector_batch_data", return_value={"BBCA.JK": _mock_df(), "BBRI.JK": _mock_df()})
def test_sector_overview_endpoint(mock_batch):
    response = client.get("/api/v1/banks/overview?period=1y", headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["total_loaded"] == 2
    assert body["period"] == "1y"
    assert len(body["items"]) == 2
    assert body["items"][0]["ticker"] in {"BBCA.JK", "BBRI.JK"}


# ── Near-Realtime Market Quote ──────────────────────────────────────────────

@patch("app.routers.market.get_live_quote", return_value=_mock_quote())
def test_market_quote_endpoint(mock_quote):
    response = client.get("/api/v1/market/quote/BBCA.JK", headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["ticker"] == "BBCA.JK"
    assert body["short_name"] == "Bank BCA"
    assert body["last_price"] == 9850.0


def test_market_quote_rejects_non_bank():
    response = client.get("/api/v1/market/quote/AAPL", headers=VALID_HEADERS)
    assert response.status_code == 400


# ── Module 1: Statistical Profiler ──────────────────────────────────────────

@patch("app.routers.profiler.get_historical_data", return_value=_mock_df())
def test_profiler_endpoint_success(mock_data):
    response = client.get("/api/v1/profiler/BBCA.JK?period=1y", headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["ticker"] == "BBCA.JK"
    assert body["short_name"] == "Bank BCA"
    assert body["company_name"] == "PT Bank Central Asia Tbk"
    assert "last_close" in body
    assert "metrics" in body
    assert "normality_test" in body
    assert "qq_plot" in body
    assert "price_history" in body
    assert "insights" in body and len(body["insights"]) >= 3
    assert "data_as_of" in body
    assert "generated_at" in body
    assert "disclaimer" in body


def test_profiler_endpoint_invalid_ticker():
    response = client.get("/api/v1/profiler/INVALID$$$", headers=VALID_HEADERS)
    assert response.status_code == 400


def test_profiler_endpoint_rejects_non_bank_ticker():
    """Ticker non-bank seperti BTC-USD atau AAPL harus ditolak 400 oleh whitelist bank BEI."""
    response = client.get("/api/v1/profiler/BTC-USD?period=1y", headers=VALID_HEADERS)
    assert response.status_code == 400


def test_profiler_endpoint_missing_api_key():
    """Tanpa X-API-Key harus mendapat 403 Forbidden."""
    response = client.get("/api/v1/profiler/BBCA.JK?period=1y")
    assert response.status_code == 403


def test_profiler_endpoint_wrong_api_key():
    """API key salah harus mendapat 403 Forbidden."""
    response = client.get(
        "/api/v1/profiler/BBCA.JK?period=1y",
        headers={"X-API-Key": "totally-wrong-key-999"},
    )
    assert response.status_code == 403


# ── Module 2: Risk & Monte Carlo ─────────────────────────────────────────────

@patch("app.routers.risk.get_historical_data", return_value=_mock_df())
def test_risk_endpoint_success(mock_data):
    payload = {
        "ticker": "BBCA.JK",
        "period": "1y",
        "investment_amount": 10_000_000,
        "confidence_level": 0.95,
        "days_ahead": 20,
        "iterations": 300,
    }
    response = client.post("/api/v1/risk/simulate", json=payload, headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["ticker"] == "BBCA.JK"
    assert body["short_name"] == "Bank BCA"
    assert "var_metrics" in body
    assert "monte_carlo" in body
    assert "insights" in body and len(body["insights"]) >= 2


def test_risk_endpoint_rejects_non_bank_ticker():
    payload = {"ticker": "AAPL", "period": "1y"}
    response = client.post("/api/v1/risk/simulate", json=payload, headers=VALID_HEADERS)
    assert response.status_code == 400


def test_risk_endpoint_rejects_excessive_iterations():
    payload = {
        "ticker": "BBCA.JK",
        "iterations": 999_999,  # Melebihi batas Pydantic (le=2000)
    }
    response = client.post("/api/v1/risk/simulate", json=payload, headers=VALID_HEADERS)
    assert response.status_code == 422


def test_risk_endpoint_missing_api_key():
    """Tanpa X-API-Key harus mendapat 403 Forbidden."""
    payload = {
        "ticker": "BBCA.JK",
        "period": "1y",
        "investment_amount": 10_000_000,
        "confidence_level": 0.95,
        "days_ahead": 20,
        "iterations": 300,
    }
    response = client.post("/api/v1/risk/simulate", json=payload)
    assert response.status_code == 403


def test_risk_endpoint_wrong_api_key():
    """API key salah harus mendapat 403 Forbidden."""
    payload = {
        "ticker": "BBCA.JK",
        "period": "1y",
        "investment_amount": 10_000_000,
        "confidence_level": 0.95,
        "days_ahead": 20,
        "iterations": 300,
    }
    response = client.post(
        "/api/v1/risk/simulate",
        json=payload,
        headers={"X-API-Key": "totally-wrong-key-999"},
    )
    assert response.status_code == 403
