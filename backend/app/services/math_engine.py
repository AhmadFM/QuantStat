import numpy as np
import pandas as pd
from scipy import stats

from app.core.banks import get_asset_info
from app.core.config import settings
from app.schemas.profiler import (
    DescriptiveMetrics,
    HistogramBin,
    NormalityTestResult,
    PricePoint,
    ProfilerResponse,
    QQPoint,
)
from app.services.interpretation import generate_profiler_insights
from app.services.market_data import format_wib, now_wib

TRADING_DAYS_PER_YEAR = 252


def calculate_profiler(ticker: str, period: str, df: pd.DataFrame) -> ProfilerResponse:
    returns = df["Return"].to_numpy(dtype=float)
    n = len(returns)
    rf = settings.RISK_FREE_RATE

    # 1. Statistika Deskriptif
    mean_daily = float(np.mean(returns))
    std_daily = float(np.std(returns, ddof=1))
    ann_return = mean_daily * TRADING_DAYS_PER_YEAR
    ann_vol = std_daily * np.sqrt(TRADING_DAYS_PER_YEAR)
    sharpe = (ann_return - rf) / ann_vol if ann_vol > 0 else 0.0

    q1, median, q3 = np.percentile(returns, [25, 50, 75])

    metrics = DescriptiveMetrics(
        mean_daily_return=round(mean_daily, 6),
        annualized_return=round(ann_return, 4),
        daily_volatility=round(std_daily, 6),
        annualized_volatility=round(ann_vol, 4),
        sharpe_ratio=round(sharpe, 4),
        skewness=round(float(stats.skew(returns)), 4),
        kurtosis=round(float(stats.kurtosis(returns)), 4),  # Excess kurtosis
        min_return=round(float(np.min(returns)), 6),
        max_return=round(float(np.max(returns)), 6),
        q1_return=round(float(q1), 6),
        median_return=round(float(median), 6),
        q3_return=round(float(q3), 6),
    )

    # 2. Uji Normalitas (alpha = 0.05)
    if n <= 5000:
        stat_val, p_val = stats.shapiro(returns)
        test_name = "Shapiro-Wilk"
    else:
        stat_val, p_val = stats.jarque_bera(returns)
        test_name = "Jarque-Bera"

    is_normal = bool(p_val >= 0.05)
    interpretation = (
        "Data return harian cenderung berdistribusi normal (p >= 0,05)."
        if is_normal
        else "Data return harian TIDAK berdistribusi normal (p < 0,05); waspadai risiko ekor ekstrem (fat-tail)."
    )

    normality = NormalityTestResult(
        test_name=test_name,
        statistic=round(float(stat_val), 4),
        p_value=round(float(p_val), 6),
        is_normal=is_normal,
        interpretation=interpretation,
    )

    # 3. Data Histogram & Kurva Distribusi Normal
    counts, bin_edges = np.histogram(returns, bins=20)
    bin_width = bin_edges[1] - bin_edges[0]
    histogram_data = []
    for i in range(len(counts)):
        center = float((bin_edges[i] + bin_edges[i + 1]) / 2)
        pdf_val = float(stats.norm.pdf(center, mean_daily, std_daily) * n * bin_width) if std_daily > 0 else 0.0
        histogram_data.append(
            HistogramBin(
                bin_center=round(center, 6),
                frequency=int(counts[i]),
                normal_pdf=round(pdf_val, 4),
            )
        )

    # 4. Data Riwayat Harga (dibatasi max 250 titik agar ringan di HP Android)
    step = max(1, len(df) // 250)
    sampled_df = df.iloc[::step]
    price_history = [
        PricePoint(date=idx.strftime("%Y-%m-%d"), close=round(float(row["Close"]), 2))
        for idx, row in sampled_df.iterrows()
    ]

    # 5. Data QQ-Plot (kuantil normal teoritis vs kuantil return empiris, max 100 titik)
    theoretical_q, sample_q = stats.probplot(returns, dist="norm", fit=False)
    qq_step = max(1, len(theoretical_q) // 100)
    qq_plot = [
        QQPoint(
            theoretical_quantile=round(float(t), 4),
            sample_quantile=round(float(s), 6),
        )
        for t, s in zip(theoretical_q[::qq_step], sample_q[::qq_step])
    ]

    last_close = round(float(df["Close"].iloc[-1]), 2)
    data_as_of = df.index[-1].strftime("%Y-%m-%d")
    generated_at = format_wib(now_wib())

    asset = get_asset_info(ticker)
    short_name = asset.short_name if asset else ticker
    company_name = asset.company_name if asset else ticker
    category = asset.category if asset else "Saham Bank BEI"
    is_benchmark = asset.is_benchmark if asset else False

    insights = generate_profiler_insights(
        short_name=short_name,
        metrics=metrics,
        normality=normality,
        risk_free_rate=rf,
    )

    return ProfilerResponse(
        ticker=ticker,
        short_name=short_name,
        company_name=company_name,
        category=category,
        is_benchmark=is_benchmark,
        period=period,
        total_observations=n,
        last_close=last_close,
        risk_free_rate=rf,
        data_as_of=data_as_of,
        generated_at=generated_at,
        metrics=metrics,
        normality_test=normality,
        histogram=histogram_data,
        price_history=price_history,
        qq_plot=qq_plot,
        insights=insights,
        disclaimer="Analisis ini bersifat edukatif dan statistik historis perbankan Indonesia, bukan rekomendasi investasi.",
    )
