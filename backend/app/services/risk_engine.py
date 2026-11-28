import numpy as np
import pandas as pd
from scipy import stats

from app.core.config import settings
from app.schemas.risk import (
    RiskSimulationRequest,
    VaRMetrics,
    PercentileBand,
    MonteCarloSummary,
    RiskSimulationResponse,
)


def calculate_risk_and_monte_carlo(
    clean_ticker: str,
    df: pd.DataFrame,
    req: RiskSimulationRequest,
) -> RiskSimulationResponse:
    returns = df["Return"].to_numpy(dtype=float)
    last_close = float(df["Close"].iloc[-1])

    # Batasi iterasi sesuai batas aman di .env (proteksi DoS)
    safe_iterations = min(req.iterations, settings.MAX_MONTE_CARLO_ITERATIONS)

    # 1. Perhitungan VaR & CVaR (1-Day Horizon)
    alpha = 1.0 - req.confidence_level
    mean_ret = float(np.mean(returns))
    std_ret = float(np.std(returns, ddof=1))

    # Historical VaR (persentil bawah)
    hist_var_pct = float(np.percentile(returns, alpha * 100))
    # Parametric VaR (asumsi normal)
    z_score = float(stats.norm.ppf(alpha))
    param_var_pct = mean_ret + z_score * std_ret
    # Conditional VaR / Expected Shortfall (rata-rata kerugian di bawah VaR)
    tail_losses = returns[returns <= hist_var_pct]
    cvar_pct = float(np.mean(tail_losses)) if len(tail_losses) > 0 else hist_var_pct

    # Konversi ke nilai kerugian absolut (0 jika kuantil bernilai positif / untung)
    hist_loss_pct = max(0.0, -hist_var_pct)
    param_loss_pct = max(0.0, -param_var_pct)
    cvar_loss_pct = max(0.0, -cvar_pct)

    var_metrics = VaRMetrics(
        confidence_level=req.confidence_level,
        historical_var_pct=round(hist_loss_pct, 6),
        historical_var_amount=round(hist_loss_pct * req.investment_amount, 2),
        parametric_var_pct=round(param_loss_pct, 6),
        parametric_var_amount=round(param_loss_pct * req.investment_amount, 2),
        cvar_pct=round(cvar_loss_pct, 6),
        cvar_amount=round(cvar_loss_pct * req.investment_amount, 2),
    )

    # 2. Simulasi Monte Carlo (Geometric Brownian Motion)
    # Menggunakan log return untuk akurasi GBM
    log_returns = np.log(1 + returns)
    mu = float(np.mean(log_returns))
    sigma = float(np.std(log_returns, ddof=1))
    drift = mu - 0.5 * (sigma ** 2)

    # Matriks random normal: shape (days_ahead, safe_iterations)
    rng = np.random.default_rng()
    shocks = rng.normal(loc=0.0, scale=1.0, size=(req.days_ahead, safe_iterations))
    daily_growth = np.exp(drift + sigma * shocks)

    # Bangun jalur harga mulai dari hari ke-0 (last_close)
    price_paths = np.zeros((req.days_ahead + 1, safe_iterations))
    price_paths[0] = last_close
    price_paths[1:] = last_close * np.cumprod(daily_growth, axis=0)

    final_prices = price_paths[-1]
    prob_profit = float(np.mean(final_prices > last_close))

    # Hitung pita persentil (P5, P50, P95) per hari untuk grafik Flutter
    p5_series = np.percentile(price_paths, 5, axis=1)
    p50_series = np.percentile(price_paths, 50, axis=1)
    p95_series = np.percentile(price_paths, 95, axis=1)

    percentile_bands = [
        PercentileBand(
            day=day,
            p5=round(float(p5_series[day]), 2),
            p50=round(float(p50_series[day]), 2),
            p95=round(float(p95_series[day]), 2),
        )
        for day in range(req.days_ahead + 1)
    ]

    monte_carlo = MonteCarloSummary(
        last_close=round(last_close, 2),
        days_ahead=req.days_ahead,
        iterations=safe_iterations,
        expected_final_price=round(float(np.mean(final_prices)), 2),
        median_final_price=round(float(np.median(final_prices)), 2),
        worst_case_p5=round(float(p5_series[-1]), 2),
        best_case_p95=round(float(p95_series[-1]), 2),
        probability_of_profit=round(prob_profit, 4),
        percentile_bands=percentile_bands,
    )

    return RiskSimulationResponse(
        ticker=clean_ticker,
        period=req.period,
        investment_amount=req.investment_amount,
        var_metrics=var_metrics,
        monte_carlo=monte_carlo,
        disclaimer="Simulasi Monte Carlo dan VaR adalah estimasi probabilistik berbasis data historis, bukan jaminan kinerja masa depan.",
    )