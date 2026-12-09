from typing import List

from app.schemas.common import InsightItem
from app.schemas.profiler import DescriptiveMetrics, NormalityTestResult
from app.schemas.risk import MonteCarloSummary, VaRMetrics


def _fmt_rp(value: float) -> str:
    return f"Rp {value:,.0f}".replace(",", ".")


def generate_profiler_insights(
    short_name: str,
    metrics: DescriptiveMetrics,
    normality: NormalityTestResult,
    risk_free_rate: float,
) -> List[InsightItem]:
    insights: List[InsightItem] = []

    # 1. Volatilitas tahunan
    vol_pct = metrics.annualized_volatility * 100
    if vol_pct < 20:
        vol_level = "positive"
        vol_desc = (
            f"Volatilitas tahunan {short_name} sebesar {vol_pct:.2f}% tergolong RENDAH "
            "(< 20%), menandakan pergerakan harga relatif stabil."
        )
    elif vol_pct <= 35:
        vol_level = "neutral"
        vol_desc = (
            f"Volatilitas tahunan {short_name} sebesar {vol_pct:.2f}% tergolong SEDANG "
            "(20%–35%), umum terjadi pada saham perbankan aktif di BEI."
        )
    else:
        vol_level = "warning"
        vol_desc = (
            f"Volatilitas tahunan {short_name} sebesar {vol_pct:.2f}% tergolong TINGGI "
            "(> 35%), menandakan fluktuasi harga yang tajam dan risiko lebih besar."
        )
    insights.append(InsightItem(metric="volatility", title="Tingkat Risiko (Volatilitas)", text=vol_desc, level=vol_level))

    # 2. Sharpe Ratio vs BI-Rate
    rf_pct = risk_free_rate * 100
    sr = metrics.sharpe_ratio
    if sr < 0:
        sr_level = "warning"
        sr_desc = (
            f"Sharpe Ratio bernilai {sr:.2f} (< 0): imbal hasil tahunan ({metrics.annualized_return * 100:.2f}%) "
            f"berada di bawah suku bunga acuan BI-Rate ({rf_pct:.2f}%)."
        )
    elif sr < 1.0:
        sr_level = "neutral"
        sr_desc = (
            f"Sharpe Ratio bernilai {sr:.2f} (0–1): imbal hasil melebihi BI-Rate ({rf_pct:.2f}%), "
            "namun kompensasi terhadap risikonya masih moderat."
        )
    elif sr < 2.0:
        sr_level = "positive"
        sr_desc = (
            f"Sharpe Ratio bernilai {sr:.2f} (1–2): efisiensi imbal hasil terhadap risiko tergolong BAIK "
            f"dibandingkan BI-Rate ({rf_pct:.2f}%)."
        )
    else:
        sr_level = "positive"
        sr_desc = (
            f"Sharpe Ratio bernilai {sr:.2f} (> 2): efisiensi imbal hasil terhadap risiko SANGAT BAIK "
            f"jauh melampaui BI-Rate ({rf_pct:.2f}%)."
        )
    insights.append(InsightItem(metric="sharpe_ratio", title="Efisiensi Imbal Hasil (Sharpe Ratio)", text=sr_desc, level=sr_level))

    # 3. Skewness & Kurtosis (Bentuk Distribusi)
    sk = metrics.skewness
    ku = metrics.kurtosis
    if sk < -0.5:
        sk_text = f"Skewness negatif ({sk:.2f}) mengindikasikan kecenderungan ekor kiri lebih panjang (rawan penurunan tajam)."
        shape_level = "warning"
    elif sk > 0.5:
        sk_text = f"Skewness positif ({sk:.2f}) menunjukkan peluang lonjakan return positif lebih menonjol dibanding penurunan ekstrem."
        shape_level = "positive"
    else:
        sk_text = f"Skewness ({sk:.2f}) relatif simetris di sekitar rata-rata."
        shape_level = "neutral"

    if ku > 1.0:
        ku_text = f" Excess Kurtosis ({ku:.2f} > 1) menandakan distribusi berekor tebal (fat-tail / leptokurtic), sehingga pergerakan ekstrem terjadi lebih sering daripada kurva normal."
        shape_level = "warning"
    else:
        ku_text = f" Excess Kurtosis ({ku:.2f}) tidak menunjukkan penebalan ekor yang ekstrem."

    insights.append(
        InsightItem(
            metric="distribution_shape",
            title="Bentuk Distribusi (Skewness & Kurtosis)",
            text=sk_text + ku_text,
            level=shape_level,
        )
    )

    # 4. Implikasi Uji Normalitas untuk VaR
    if normality.is_normal:
        norm_text = (
            f"Berdasarkan uji {normality.test_name} (p = {normality.p_value:.4f} >= 0,05), "
            "asumsi distribusi normal dapat diterima sehingga metode VaR Parametrik relatif selaras dengan data empiris."
        )
        norm_level = "positive"
    else:
        norm_text = (
            f"Berdasarkan uji {normality.test_name} (p = {normality.p_value:.4f} < 0,05), "
            "return harian tidak berdistribusi normal. Disarankan mengutamakan VaR Historis dan CVaR pada Modul 2."
        )
        norm_level = "warning"
    insights.append(InsightItem(metric="normality", title="Kesimpulan Uji Normalitas", text=norm_text, level=norm_level))

    return insights


def generate_risk_insights(
    short_name: str,
    investment_amount: float,
    var_metrics: VaRMetrics,
    monte_carlo: MonteCarloSummary,
) -> List[InsightItem]:
    insights: List[InsightItem] = []
    conf_pct = int(round(var_metrics.confidence_level * 100))
    tail_pct = 100 - conf_pct

    # 1. Interpretasi VaR & CVaR
    var_text = (
        f"Dengan tingkat keyakinan {conf_pct}% dan modal {_fmt_rp(investment_amount)}, "
        f"potensi kerugian harian {short_name} secara historis tidak melebihi "
        f"{_fmt_rp(var_metrics.historical_var_amount)} ({var_metrics.historical_var_pct * 100:.2f}%). "
        f"Namun bila skenario {tail_pct}% terburuk terjadi, rata-rata kerugian (CVaR) mencapai "
        f"{_fmt_rp(var_metrics.cvar_amount)} ({var_metrics.cvar_pct * 100:.2f}%)."
    )
    insights.append(
        InsightItem(
            metric="var_cvar",
            title=f"Estimasi Kerugian Harian (VaR & CVaR {conf_pct}%)",
            text=var_text,
            level="warning" if var_metrics.cvar_pct >= 0.04 else "neutral",
        )
    )

    # 2. Perbandingan Parametric vs Historical VaR
    diff_pct = abs(var_metrics.historical_var_pct - var_metrics.parametric_var_pct) * 100
    if diff_pct >= 0.4:
        comp_text = (
            f"Terdapat selisih cukup lebar ({diff_pct:.2f} poin persen) antara VaR Historis "
            f"({var_metrics.historical_var_pct * 100:.2f}%) dan VaR Parametrik "
            f"({var_metrics.parametric_var_pct * 100:.2f}%). Hal ini mengindikasikan return tidak sepenuhnya normal; "
            "gunakan VaR Historis & CVaR sebagai acuan utama."
        )
        comp_level = "warning"
    else:
        comp_text = (
            f"VaR Historis ({var_metrics.historical_var_pct * 100:.2f}%) dan VaR Parametrik "
            f"({var_metrics.parametric_var_pct * 100:.2f}%) relatif berdekatan (selisih {diff_pct:.2f} poin persen), "
            "menunjukkan kedua pendekatan memberikan estimasi risiko yang konsisten."
        )
        comp_level = "positive"
    insights.append(
        InsightItem(
            metric="var_comparison",
            title="Perbandingan VaR Parametrik vs Historis",
            text=comp_text,
            level=comp_level,
        )
    )

    # 3. Interpretasi Monte Carlo
    prob_pct = monte_carlo.probability_of_profit * 100
    mc_level = "positive" if prob_pct >= 55 else ("warning" if prob_pct < 45 else "neutral")
    mc_text = (
        f"Dari {monte_carlo.iterations} skenario simulasi GBM selama {monte_carlo.days_ahead} hari bursa, "
        f"peluang harga akhir {short_name} berada di atas harga awal ({_fmt_rp(monte_carlo.last_close)}) "
        f"adalah {prob_pct:.1f}%. Rentang 90% proyeksi harga berada di antara "
        f"{_fmt_rp(monte_carlo.worst_case_p5)} (P5) hingga {_fmt_rp(monte_carlo.best_case_p95)} (P95) "
        f"dengan median {_fmt_rp(monte_carlo.median_final_price)}."
    )
    insights.append(
        InsightItem(
            metric="monte_carlo",
            title=f"Kesimpulan Proyeksi Monte Carlo ({monte_carlo.days_ahead} Hari)",
            text=mc_text,
            level=mc_level,
        )
    )

    return insights
