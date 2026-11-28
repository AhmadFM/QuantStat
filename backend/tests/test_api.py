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


# ── Health (tidak butuh API key) ─────────────────────────────────────────────

def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


# ── Module 1: Statistical Profiler ──────────────────────────────────────────

@patch("app.routers.profiler.get_historical_data", return_value=_mock_df())
def test_profiler_endpoint_success(mock_data):
    response = client.get("/api/v1/profiler/BBCA.JK?period=1y", headers=VALID_HEADERS)
    assert response.status_code == 200
    body = response.json()
    assert body["ticker"] == "BBCA.JK"
    assert "last_close" in body
    assert "metrics" in body
    assert "normality_test" in body
    assert "qq_plot" in body
    assert "price_history" in body
    assert "disclaimer" in body


def test_profiler_endpoint_invalid_ticker():
    response = client.get("/api/v1/profiler/INVALID$$$", headers=VALID_HEADERS)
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
    assert "var_metrics" in body
    assert "monte_carlo" in body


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
