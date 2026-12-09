# Laporan Hasil Percobaan Empiris — QuantStat Bank

**Waktu Pengambilan Data:** 2026-12-09 11:12 WIB  
**Data Historis Terakhir:** `2026-12-09` (Periode `1y`)  
**Parameter Simulasi:** Modal `Rp 10.000.000` · Tingkat Keyakinan `95%` · Horizon `30` hari bursa · `1000` iterasi (`seed=42`) · BI-Rate Acuan `6.00%`

Percobaan ini dapat direproduksi kapan saja dengan menjalankan:
```bash
cd backend && .\venv\Scripts\python.exe scripts/run_experiment.py
```

---

## 1. Statistika Deskriptif & Uji Normalitas (Modul 1)

| Bank / Indeks | Ticker | Obs (n) | Return/Thn | Volatilitas/Thn | Sharpe | Skewness | Exc. Kurtosis | Uji Normalitas (p-value) | Normal? |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- | :--- |
| Bank BCA | `BBCA.JK` | 239 | -19.00% | 40.02% | -0.62 | -0.54 | 5.77 | Shapiro-Wilk (`0.0000`) | Tidak |
| Bank BRI | `BBRI.JK` | 239 | -3.63% | 36.46% | -0.26 | -0.63 | 8.18 | Shapiro-Wilk (`0.0000`) | Tidak |
| Bank Mandiri | `BMRI.JK` | 239 | -3.57% | 36.05% | -0.27 | -0.31 | 9.59 | Shapiro-Wilk (`0.0000`) | Tidak |
| Bank BNI | `BBNI.JK` | 239 | -5.31% | 36.47% | -0.31 | -0.03 | 5.66 | Shapiro-Wilk (`0.0000`) | Tidak |
| BSI (Bank Syariah Indonesia) | `BRIS.JK` | 239 | -61.77% | 46.53% | -1.46 | 0.59 | 5.79 | Shapiro-Wilk (`0.0000`) | Tidak |
| IHSG | `^JKSE` | 239 | -47.58% | 29.28% | -1.83 | -1.02 | 7.54 | Shapiro-Wilk (`0.0000`) | Tidak |
| Indeks LQ45 | `^JKLQ45` | 239 | -39.74% | 31.87% | -1.44 | -1.02 | 10.83 | Shapiro-Wilk (`0.0000`) | Tidak |
| Jakarta Islamic Index (JII) | `^JKII` | 239 | -61.00% | 36.68% | -1.83 | -0.78 | 5.09 | Shapiro-Wilk (`0.0000`) | Tidak |

---

## 2. Perbandingan VaR, CVaR & Uji Validitas Pelanggaran (Backtest 95%)

Secara teoritis, pada tingkat keyakinan **95%**, persentase hari di mana kerugian aktual melampaui VaR idealnya mendekati **5,0%**.

| Bank / Indeks | Hist. VaR 95% | Param. VaR 95% | CVaR 95% | Hist. VaR (Rp) | CVaR (Rp) | Pelanggaran Hist. | Pelanggaran Param. |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Bank BCA | 3.78% | 4.22% | 6.27% | Rp 377.986 | Rp 627.374 | 5.02% | 4.18% |
| Bank BRI | 3.44% | 3.79% | 5.25% | Rp 344.310 | Rp 524.882 | 5.02% | 3.35% |
| Bank Mandiri | 2.99% | 3.75% | 4.81% | Rp 298.818 | Rp 481.369 | 5.02% | 2.51% |
| Bank BNI | 3.11% | 3.80% | 5.10% | Rp 311.140 | Rp 510.340 | 5.02% | 2.93% |
| BSI (Bank Syariah Indonesia) | 3.85% | 5.07% | 6.49% | Rp 384.535 | Rp 648.765 | 5.02% | 3.77% |
| IHSG | 3.47% | 3.22% | 4.93% | Rp 346.592 | Rp 493.274 | 5.02% | 6.28% |
| Indeks LQ45 | 3.29% | 3.46% | 5.20% | Rp 329.235 | Rp 519.603 | 5.02% | 4.60% |
| Jakarta Islamic Index (JII) | 4.07% | 4.04% | 6.20% | Rp 406.956 | Rp 620.319 | 5.02% | 5.02% |

---

## 3. Proyeksi Monte Carlo GBM (30 Hari Bursa, 1.000 Iterasi, `seed=42`)

| Bank / Indeks | Harga Awal | Pesimis (P5) | Median (P50) | Optimis (P95) | Peluang Profit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Bank BCA | 5,925.00 | 4,597.54 | 5,717.18 | 7,124.59 | 40.7% |
| Bank BRI | 3,020.00 | 2,440.11 | 2,976.03 | 3,636.68 | 46.4% |
| Bank Mandiri | 3,940.00 | 3,194.16 | 3,884.34 | 4,732.66 | 46.5% |
| Bank BNI | 3,550.00 | 2,867.08 | 3,491.86 | 4,260.94 | 45.8% |
| BSI (Bank Syariah Indonesia) | 1,110.00 | 788.38 | 1,012.41 | 1,303.26 | 28.6% |
| IHSG | 5,288.49 | 4,234.05 | 4,968.09 | 5,838.47 | 27.2% |
| Indeks LQ45 | 553.81 | 440.47 | 524.33 | 625.22 | 32.7% |
| Jakarta Islamic Index (JII) | 303.56 | 228.58 | 279.30 | 341.94 | 25.4% |

---

## 4. Pembahasan & Kesimpulan Percobaan

1. **Efisiensi Risiko–Imbal Hasil (Sharpe Ratio):** Di antara 5 bank besar yang diuji terhadap BI-Rate `6.00%`, **Bank BRI** (`BBRI.JK`) mencatat *Sharpe Ratio* tertinggi sebesar **-0.26** (return tahunan `-3.63%`, volatilitas `36.46%`).
2. **Profil Volatilitas:** Bank dengan fluktuasi paling stabil adalah **Bank Mandiri** (`36.05%`/tahun), sedangkan yang paling volatil adalah **BSI (Bank Syariah Indonesia)** (`46.53%`/tahun).
3. **Uji Normalitas & Fenomena Fat-Tail:** Sebanyak **5 dari 5 bank** menolak hipotesis distribusi normal (Shapiro-Wilk $p < 0{,}05$) dengan *excess kurtosis* positif. Temuan ini konsisten dengan literatur keuangan empiris bahwa return saham perbankan memiliki ekor tebal (*leptokurtic*).
4. **Validitas VaR & Pentingnya CVaR:** Pada tabel backtest 95%, tingkat pelanggaran *Historical VaR* konsisten mendekati target teoritis 5%, sedangkan *CVaR (Expected Shortfall)* selalu lebih besar dari VaR karena mengukur rata-rata kerugian saat skenario 5% terburuk terjadi. Oleh karena itu, pada saham bank yang tidak normal, penggunaan **Historical VaR dan CVaR** lebih direkomendasikan daripada Parametric VaR semata.
5. **Batasan Penelitian:** Data diambil dari Yahoo Finance (*near-realtime*, estimasi delay ±10–15 menit untuk BEI). Hasil proyeksi Monte Carlo bersifat probabilistik berbasis distribusi historis dan bukan rekomendasi investasi.
