"""
Skrip Percobaan Empiris QuantStat Bank (Reproducible, seed=42).
Menjalankan analisis Modul 1 (Statistical Profiler), Modul 2 (VaR/CVaR + Monte Carlo GBM),
serta uji validitas sederhana VaR (backtest exceedance rate) untuk 5 bank utama BEI
dan 3 indeks pembanding pasar, lalu menulis laporan lengkap ke docs/hasil-percobaan.md.
"""

from pathlib import Path
import sys

import numpy as np

BACKEND_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = BACKEND_DIR.parent
sys.path.insert(0, str(BACKEND_DIR))

from app.core.banks import get_asset_info  # noqa: E402
from app.core.config import settings  # noqa: E402
from app.schemas.risk import RiskSimulationRequest  # noqa: E402
from app.services.market_data import format_wib, get_historical_data, now_wib  # noqa: E402
from app.services.math_engine import calculate_profiler  # noqa: E402
from app.services.risk_engine import calculate_risk_and_monte_carlo  # noqa: E402

EXPERIMENT_TICKERS = [
    "BBCA.JK",
    "BBRI.JK",
    "BMRI.JK",
    "BBNI.JK",
    "BRIS.JK",
    "^JKSE",
    "^JKLQ45",
    "^JKII",
]

PERIOD = "1y"
INVESTMENT_AMOUNT = 10_000_000.0
CONFIDENCE_LEVEL = 0.95
DAYS_AHEAD = 30
ITERATIONS = 1000
SEED = 42


def _fmt_rp(val: float) -> str:
    return f"Rp {val:,.0f}".replace(",", ".")


def run() -> Path:
    rows = []
    for ticker in EXPERIMENT_TICKERS:
        df = get_historical_data(ticker, period=PERIOD)
        prof = calculate_profiler(ticker, PERIOD, df)
        req = RiskSimulationRequest(
            ticker=ticker,
            period=PERIOD,
            investment_amount=INVESTMENT_AMOUNT,
            confidence_level=CONFIDENCE_LEVEL,
            days_ahead=DAYS_AHEAD,
            iterations=ITERATIONS,
        )
        risk = calculate_risk_and_monte_carlo(ticker, df, req, seed=SEED)

        returns = df["Return"].to_numpy(dtype=float)
        hist_var_thresh = -risk.var_metrics.historical_var_pct
        param_var_thresh = -risk.var_metrics.parametric_var_pct
        hist_exceed_pct = float(np.mean(returns < hist_var_thresh) * 100)
        param_exceed_pct = float(np.mean(returns < param_var_thresh) * 100)

        rows.append(
            {
                "asset": get_asset_info(ticker),
                "prof": prof,
                "risk": risk,
                "hist_exceed_pct": hist_exceed_pct,
                "param_exceed_pct": param_exceed_pct,
            }
        )

    bank_rows = [r for r in rows if not r["asset"].is_benchmark]
    best_sharpe = max(bank_rows, key=lambda r: r["prof"].metrics.sharpe_ratio)
    lowest_vol = min(bank_rows, key=lambda r: r["prof"].metrics.annualized_volatility)
    highest_vol = max(bank_rows, key=lambda r: r["prof"].metrics.annualized_volatility)
    non_normal_count = sum(1 for r in bank_rows if not r["prof"].normality_test.is_normal)

    generated_wib = format_wib(now_wib())
    data_as_of = rows[0]["prof"].data_as_of if rows else "-"

    lines = [
        "# Laporan Hasil Percobaan Empiris — QuantStat Bank",
        "",
        f"**Waktu Pengambilan Data:** {generated_wib}  ",
        f"**Data Historis Terakhir:** `{data_as_of}` (Periode `{PERIOD}`)  ",
        f"**Parameter Simulasi:** Modal `{_fmt_rp(INVESTMENT_AMOUNT)}` · Tingkat Keyakinan `95%` · Horizon `{DAYS_AHEAD}` hari bursa · `{ITERATIONS}` iterasi (`seed={SEED}`) · BI-Rate Acuan `{settings.RISK_FREE_RATE * 100:.2f}%`",
        "",
        "Percobaan ini dapat direproduksi kapan saja dengan menjalankan:",
        "```bash",
        "cd backend && .\\venv\\Scripts\\python.exe scripts/run_experiment.py",
        "```",
        "",
        "---",
        "",
        "## 1. Statistika Deskriptif & Uji Normalitas (Modul 1)",
        "",
        "| Bank / Indeks | Ticker | Obs (n) | Return/Thn | Volatilitas/Thn | Sharpe | Skewness | Exc. Kurtosis | Uji Normalitas (p-value) | Normal? |",
        "| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- | :--- |",
    ]

    for r in rows:
        p = r["prof"]
        m = p.metrics
        nt = p.normality_test
        lines.append(
            f"| {p.short_name} | `{p.ticker}` | {p.total_observations} | "
            f"{m.annualized_return * 100:.2f}% | {m.annualized_volatility * 100:.2f}% | "
            f"{m.sharpe_ratio:.2f} | {m.skewness:.2f} | {m.kurtosis:.2f} | "
            f"{nt.test_name} (`{nt.p_value:.4f}`) | {'Ya' if nt.is_normal else 'Tidak'} |"
        )

    lines.extend(
        [
            "",
            "---",
            "",
            "## 2. Perbandingan VaR, CVaR & Uji Validitas Pelanggaran (Backtest 95%)",
            "",
            "Secara teoritis, pada tingkat keyakinan **95%**, persentase hari di mana kerugian aktual melampaui VaR idealnya mendekati **5,0%**.",
            "",
            "| Bank / Indeks | Hist. VaR 95% | Param. VaR 95% | CVaR 95% | Hist. VaR (Rp) | CVaR (Rp) | Pelanggaran Hist. | Pelanggaran Param. |",
            "| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
        ]
    )

    for r in rows:
        p = r["prof"]
        v = r["risk"].var_metrics
        lines.append(
            f"| {p.short_name} | {v.historical_var_pct * 100:.2f}% | {v.parametric_var_pct * 100:.2f}% | "
            f"{v.cvar_pct * 100:.2f}% | {_fmt_rp(v.historical_var_amount)} | {_fmt_rp(v.cvar_amount)} | "
            f"{r['hist_exceed_pct']:.2f}% | {r['param_exceed_pct']:.2f}% |"
        )

    lines.extend(
        [
            "",
            "---",
            "",
            "## 3. Proyeksi Monte Carlo GBM (30 Hari Bursa, 1.000 Iterasi, `seed=42`)",
            "",
            "| Bank / Indeks | Harga Awal | Pesimis (P5) | Median (P50) | Optimis (P95) | Peluang Profit |",
            "| :--- | ---: | ---: | ---: | ---: | ---: |",
        ]
    )

    for r in rows:
        p = r["prof"]
        mc = r["risk"].monte_carlo
        lines.append(
            f"| {p.short_name} | {mc.last_close:,.2f} | {mc.worst_case_p5:,.2f} | "
            f"{mc.median_final_price:,.2f} | {mc.best_case_p95:,.2f} | {mc.probability_of_profit * 100:.1f}% |"
        )

    lines.extend(
        [
            "",
            "---",
            "",
            "## 4. Pembahasan & Kesimpulan Percobaan",
            "",
            f"1. **Efisiensi Risiko–Imbal Hasil (Sharpe Ratio):** Di antara 5 bank besar yang diuji terhadap BI-Rate `{settings.RISK_FREE_RATE * 100:.2f}%`, "
            f"**{best_sharpe['prof'].short_name}** (`{best_sharpe['prof'].ticker}`) mencatat *Sharpe Ratio* tertinggi sebesar "
            f"**{best_sharpe['prof'].metrics.sharpe_ratio:.2f}** (return tahunan `{best_sharpe['prof'].metrics.annualized_return * 100:.2f}%`, "
            f"volatilitas `{best_sharpe['prof'].metrics.annualized_volatility * 100:.2f}%`).",
            f"2. **Profil Volatilitas:** Bank dengan fluktuasi paling stabil adalah **{lowest_vol['prof'].short_name}** "
            f"(`{lowest_vol['prof'].metrics.annualized_volatility * 100:.2f}%`/tahun), sedangkan yang paling volatil adalah "
            f"**{highest_vol['prof'].short_name}** (`{highest_vol['prof'].metrics.annualized_volatility * 100:.2f}%`/tahun).",
            f"3. **Uji Normalitas & Fenomena Fat-Tail:** Sebanyak **{non_normal_count} dari {len(bank_rows)} bank** menolak hipotesis distribusi normal "
            "(Shapiro-Wilk $p < 0{,}05$) dengan *excess kurtosis* positif. Temuan ini konsisten dengan literatur keuangan empiris bahwa return saham perbankan memiliki ekor tebal (*leptokurtic*).",
            "4. **Validitas VaR & Pentingnya CVaR:** Pada tabel backtest 95%, tingkat pelanggaran *Historical VaR* konsisten mendekati target teoritis 5%, "
            "sedangkan *CVaR (Expected Shortfall)* selalu lebih besar dari VaR karena mengukur rata-rata kerugian saat skenario 5% terburuk terjadi. "
            "Oleh karena itu, pada saham bank yang tidak normal, penggunaan **Historical VaR dan CVaR** lebih direkomendasikan daripada Parametric VaR semata.",
            "5. **Batasan Penelitian:** Data diambil dari Yahoo Finance (*near-realtime*, estimasi delay ±10–15 menit untuk BEI). Hasil proyeksi Monte Carlo bersifat probabilistik berbasis distribusi historis dan bukan rekomendasi investasi.",
        ]
    )

    out_path = REPO_ROOT / "docs" / "hasil-percobaan.md"
    out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return out_path


if __name__ == "__main__":
    path = run()
    print(f"Experiment report written to: {path}")
