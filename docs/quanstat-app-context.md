# QuantStat Bank — Cetak Biru Perancangan & SSDLC Aplikasi Analisis Risiko & Statistika Saham Perbankan Indonesia (Near-Realtime)

**Tech Stack:** Flutter (Android & Web) + Python FastAPI + `yfinance`  
**Prioritas Platform:** Android & Web Statis (GitHub Pages) + Backend Render.com  
**Fokus Subjek:** 29 Saham Bank Terdaftar di Bursa Efek Indonesia (BEI) + 3 Indeks Pembanding Pasar (`^JKSE`, `^JKLQ45`, `^JKII`)  
**Fokus Fitur Fase 1:** Sampul Depan (HCI), Ringkasan Sektor Perbankan (*Near-Realtime*), Modul 1 (Statistical Profiler), Modul 2 (VaR & Monte Carlo Simulator), serta Interpretasi Otomatis & Metodologi

---

## 0. Ringkasan Proyek, Pertanyaan Penelitian & Pemetaan Materi Statistika

**QuantStat Bank** adalah aplikasi analisis risiko dan statistika pasar keuangan khusus **sektor perbankan Indonesia (BEI)** secara *near-realtime* berbasis data Yahoo Finance (`yfinance`). Data harga penutupan yang disesuaikan (*Adjusted Close*) dalam mata uang **Rupiah (Rp)** diubah menjadi imbal hasil harian (*Daily Return*):

$$R_t = \frac{P_t - P_{t-1}}{P_{t-1}}$$

### Pertanyaan Penelitian yang Dijawab Aplikasi
1. Bagaimana profil imbal hasil dan risiko (*Mean Return*, Volatilitas tahunan, *Sharpe Ratio* terhadap BI-Rate $6{,}00\%$, *Skewness*, dan *Excess Kurtosis*) dari masing-masing saham bank di Indonesia?
2. Apakah *daily return* saham perbankan Indonesia mengikuti Distribusi Normal? (Diuji via Shapiro-Wilk / Jarque-Bera dan *QQ-Plot*).
3. Berapa estimasi kerugian maksimum 1 hari (*Parametric VaR*, *Historical VaR*, dan *CVaR / Expected Shortfall*) untuk modal Rupiah tertentu, dan kapan *Historical VaR* lebih akurat daripada *Parametric VaR*?
4. Bagaimana rentang proyeksi harga saham bank 30–90 hari ke depan berdasarkan simulasi *Monte Carlo* (*Geometric Brownian Motion*)?
5. Bank mana yang paling efisien (*Sharpe Ratio* tertinggi) atau paling berisiko (volatilitas & VaR tertinggi) di antara 29 bank BEI dibandingkan indeks pembanding pasar?

### Cakupan Aset Resmi (29 Bank BEI + 3 Indeks Pembanding)
Setiap aset disimpan dengan 3 identitas: **Nama Bank Populer (`short_name`)**, **Nama Resmi Emiten (`company_name`)**, dan **Kode Ticker (`ticker`)**.
* **BUMN / Afiliasi (5):** `BBRI.JK` (Bank BRI), `BMRI.JK` (Bank Mandiri), `BBNI.JK` (Bank BNI), `BBTN.JK` (Bank BTN), `AGRO.JK` (Bank Raya)
* **Swasta Nasional (12):** `BBCA.JK` (Bank BCA), `BNGA.JK` (CIMB Niaga), `NISP.JK` (OCBC Indonesia), `BDMN.JK` (Bank Danamon), `PNBN.JK` (Panin Bank), `MEGA.JK` (Bank Mega), `BNLI.JK` (PermataBank), `BNII.JK` (Maybank Indonesia), `BBKP.JK` (KB Bank), `BTPN.JK` (SMBC Indonesia / BTPN), `BSIM.JK` (Bank Sinarmas), `MAYA.JK` (Bank Mayapada)
* **Syariah (4):** `BRIS.JK` (BSI), `BTPS.JK` (BTPN Syariah), `PNBS.JK` (Panin Dubai Syariah), `BANK.JK` (Bank Aladin Syariah)
* **BPD / Daerah (3):** `BJBR.JK` (Bank BJB), `BJTM.JK` (Bank Jatim), `BEKS.JK` (Bank Banten)
* **Bank Digital (5):** `ARTO.JK` (Bank Jago), `BBYB.JK` (Bank Neo Commerce), `BBHI.JK` (Allo Bank), `AMAR.JK` (Amar Bank), `BABP.JK` (MNC Bank)
* **Indeks Pembanding Pasar (3):** `^JKSE` (IHSG), `^JKLQ45` (LQ45), `^JKII` (Jakarta Islamic Index / JII)

### Cakupan Modul & Roadmap Materi
| Fase | Modul | Materi Probabilitas & Statistika | Penerapan pada Aplikasi |
| :--- | :--- | :--- | :--- |
| **Fase 1 (MVP)** | **Sampul & Ringkasan Sektor Bank** | Komparasi Deskriptif Lintas Emiten, Pemantauan Harga *Near-Realtime* | Sampul HCI dengan *loading buffer* + koneksi server, tabel perbandingan 29 bank BEI (*live price*, % harian, *return*, volatilitas, *Sharpe*, VaR 95%). |
| **Fase 1 (MVP)** | **Modul 1: Bank Statistical Profiler** | Statistika Deskriptif (Mean, Varians, Standar Deviasi, Kuartil, *Skewness*, *Kurtosis*), Distribusi Normal, Uji Normalitas | Profil risiko & imbal hasil (*Expected Return*, Volatilitas tahunan $\sigma \times \sqrt{252}$, *Sharpe Ratio* vs BI-Rate $6{,}00\%$), harga live, histogram + kurva normal, *QQ-Plot*, uji Shapiro-Wilk / Jarque-Bera, dan interpretasi otomatis. |
| **Fase 1 (MVP)** | **Modul 2: VaR & Monte Carlo Simulator** | Probabilitas, Distribusi Kontinu ($Z$-score), *Confidence Interval*, Simulasi Stokastik | Kalkulator *Parametric VaR*, *Historical VaR*, *CVaR* dalam Rupiah, simulasi *Geometric Brownian Motion* hingga 2.000 skenario proyeksi harga, serta interpretasi & kesimpulan otomatis. |
| **Fase 2** | **Modul 3: Banking Hypothesis Lab** | Pengujian Hipotesis (Uji-$t$ 1 & 2 Sampel, *p-value*), *One-Way ANOVA* (Uji-$F$) | Uji perbedaan signifikansi performa antar kategori bank (misal: BUMN vs Swasta vs Syariah vs Bank Digital). |
| **Fase 2** | **Modul 4: Banking Correlation & CAPM** | Korelasi Pearson/Spearman, Regresi Linear ($R^2$) | Matriks *heatmap* korelasi diversifikasi portofolio saham bank serta perhitungan Beta ($\beta$) dan Alpha ($\alpha$) terhadap `^JKSE` / `^JKLQ45` / `^JKII`. |
| **Fase 2** | **Modul 5: Market Pattern Probability** | Peluang Bersyarat $P(A \mid B)$, Teorema Bayes | Estimasi probabilitas historis pola pergerakan harga saham bank, misal $P(\text{Naik}_{t+1} \mid \text{Turun}_t)$. |

---

## 1. Requirements Engineering

### 1.1 Functional Requirements (FR) — Fase 1
* **FR-00 (Sampul Depan / Cover Screen — HCI):** Aplikasi menampilkan halaman sampul terlebih dahulu sebelum masuk ke dashboard analisis, berisi nama aplikasi, fokus subjek perbankan Indonesia, identitas akademik (*placeholder* terpusat), *loading buffer* bertahap dengan keterangan status (*"Memuat cache lokal..."*, *"Menghubungkan ke server..."*, *"Menyiapkan daftar 29 bank BEI..."*), indikator kesiapan server, tombol *Mulai Analisis*, dan tombol *Tentang & Metodologi*.
* **FR-01 (Pemilihan & Validasi Saham Bank):** Pengguna memilih saham dari daftar resmi 29 bank BEI atau 3 indeks pembanding melalui pemilih interaktif (menampilkan nama populer bank, nama resmi PT, kategori, dan kode ticker) disertai pencarian cepat serta pemilihan rentang waktu historis (`1mo`, `3mo`, `6mo`, `1y`, `2y`, `3y`, `5y`, `max`). Ticker di luar daftar resmi ditolak dengan HTTP `400`.
* **FR-02 (Statistical Profiler — Modul 1):** Sistem menghitung dan menampilkan *Expected Return* (harian & tahunan), Volatilitas harian & tahunan, *Sharpe Ratio* (dengan BI-Rate $6{,}00\%$), *Skewness*, *Excess Kurtosis*, Kuartil (`Q1`, `Median`, `Q3`), serta hasil Uji Normalitas (Shapiro-Wilk / Jarque-Bera) lengkap dengan interpretasi otomatis berbahasa awam.
* **FR-03 (Visualisasi Distribusi — Modul 1):** Sistem menampilkan grafik garis harga historis, histogram *daily return* yang ditumpuk kurva Distribusi Normal teoritis, serta *QQ-Plot* dengan garis referensi normal.
* **FR-04 (Kalkulator VaR & CVaR — Modul 2):** Pengguna memasukkan nominal modal investasi (Rupiah) dan tingkat kepercayaan ($90\%$, $95\%$, atau $99\%$), lalu sistem menghitung *Parametric VaR*, *Historical VaR*, dan *CVaR* lengkap dengan interpretasi otomatis.
* **FR-05 (Simulasi Monte Carlo — Modul 2):** Pengguna memilih horizon proyeksi (`5–252` hari, default 30 hari) dan jumlah iterasi simulasi (`100–2.000` jalur), lalu sistem menampilkan grafik proyeksi pita *Confidence Interval* (`P5`, `P50`, `P95`) dan probabilitas profit.
* **FR-06 (Pembaruan Harga Near-Realtime):** Sistem menyediakan data quote terbaru (harga terakhir, perubahan & persen harian, high/low, volume, sparkline intraday, stempel waktu `WIB`, serta status jam bursa BEI: Buka/Istirahat/Tutup) dengan pembaruan otomatis tiap 60 detik saat tab aktif dan tombol *Refresh Manual*.
* **FR-07 (Ringkasan Sektor Perbankan):** Sistem menampilkan perbandingan lintas 29 bank BEI (harga terkini, perubahan harian, *annualized return*, volatilitas, *Sharpe Ratio*, dan VaR 95%) yang dapat difilter per kategori dan diurutkan, memanfaatkan *batch download* + cache 2 lapis (*server* & *lokal*).
* **FR-08 (Metodologi & Dokumentasi Percobaan):** Tersedia halaman **Tentang & Metodologi** di dalam aplikasi (penjelasan rumus, cara baca grafik, dan batasan *near-realtime*) serta skrip percobaan yang dapat direproduksi (`backend/scripts/run_experiment.py` → `docs/hasil-percobaan.md`).

### 1.2 Non-Functional Requirements (NFR)
* **Performance & Data Freshness:** Cache quote *near-realtime* TTL `60` detik; cache historis & ringkasan sektor TTL `300` detik (5 menit); seluruh 29 bank diambil lewat 1× panggilan *batch* `yf.download()`.
* **Responsiveness & HCI (Stale-While-Revalidate):** Cache lokal di perangkat (`dart:io` cache file di Android & `localStorage` di Web, tanpa dependensi eksternal) menampilkan data terakhir secara instan (mengatasi *cold start* Render $\pm 30\text{–}50$ detik) sembari memperbarui data terbaru di latar belakang dengan keterangan status yang jelas.
* **Availability & Resilience:** Sistem tetap stabil meski Yahoo Finance melakukan pembatasan akses (*rate-limiting*) melalui mekanisme *stale-cache fallback* di server dan cache lokal di klien.
* **Multi-Platform Compatibility:** Satu basis kode Flutter untuk Android (APK) dan Web (GitHub Pages) dengan *layout* adaptif.

### 1.3 Security Requirements (SR)
* **SR-01 (Input Sanitization & Asset Whitelist):** Seluruh input divalidasi ketat di sisi *client* dan *server*. Endpoint analisis menerapkan **whitelist 29 bank BEI + 3 indeks** sehingga ticker sembarangan/injeksi ditolak sebelum menyentuh `yfinance`.
* **SR-02 (Authentication & Anti-DoS):** Seluruh endpoint `/api/v1/*` dilindungi autentikasi header **`X-API-Key`** (`API_SECRET_KEY`, gagal cepat saat startup produksi jika memakai kunci default) serta *Rate Limiting* terpusat via **SlowAPI** per alamat IP (`60/menit` quote, `30/menit` profiler & banks, `15/menit` Monte Carlo, `10/menit` overview).
* **SR-03 (Data in Transit & Production Hardening):** Komunikasi produksi wajib HTTPS (`android:usesCleartextTraffic="false"` di `main/AndroidManifest.xml`), dokumentasi OpenAPI (`/docs`, `/redoc`, `/openapi.json`) dimatikan di mode produksi, CORS dikunci ke `ALLOWED_ORIGINS`, dan *global exception handler* mencegah kebocoran *stack trace*.
* **SR-04 (Disclaimer & Compliance):** Menampilkan *financial disclaimer* secara jelas pada Sampul, Modul 1, dan Modul 2 bahwa aplikasi merupakan sarana edukasi dan analisis statistik, bukan nasihat investasi resmi.

### 1.4 Batasan Penelitian (*Limitations*)
* **Delay Data Yahoo Finance:** Yahoo Finance tidak menyediakan *feed* BEI *tick-by-tick* secara gratis; harga BEI umumnya tertunda sekitar $\pm 10\text{–}15$ menit. Oleh karena itu aplikasi secara transparan menggunakan istilah ***Near-Realtime*** dan selalu menampilkan stempel waktu data terakhir (`WIB`).
* **Kalender Hari Libur Bursa:** Indikator status bursa (Buka/Istirahat/Tutup) dihitung dari jam operasional reguler BEI (Senin–Jumat, WIB) dan belum memetakan hari libur nasional/cuti bersama BEI.
* **Asumsi *Risk-Free Rate*:** Perhitungan *Sharpe Ratio* menggunakan BI-Rate acuan standar $6{,}00\%$ (`RISK_FREE_RATE=0.06`, dapat disesuaikan via *environment variable*).

---

## 2. Secure Architecture & Design

### 2.1 Arsitektur Sistem Modular & Cache 2 Lapis
```text
[Flutter App: Android APK & GitHub Pages Web]
   |-- CoverScreen (HCI Loading Buffer & Warmup /health)
   |-- MethodologyScreen (Rumus, Cara Baca, Batasan)
   +-- DashboardScreen (3 Tab: Sektor Bank | Profiler | VaR & Monte Carlo)
   +-- [Lapis 1: Local Cache (dart:io file / Web localStorage)]
       |  (HTTPS / REST JSON + Header X-API-Key)
       v
[Render.com — Python FastAPI Backend]
  |-- GET  /health                    (Health probe & warmup)
  |-- GET  /api/v1/banks              (Katalog 29 bank BEI + 3 indeks)
  |-- GET  /api/v1/banks/overview     (Ringkasan komparasi 29 bank — batch)
  |-- GET  /api/v1/market/quote/{t}   (Quote near-realtime + sparkline, TTL 60s)
  |-- GET  /api/v1/profiler/{t}       (Modul 1: Deskriptif, Normalitas, QQ-Plot, Insight)
  |-- POST /api/v1/risk/simulate      (Modul 2: VaR/CVaR, Monte Carlo GBM, Insight)
       |
       +--> [Lapis 2: Bounded In-Memory Cache + Stale Fallback]
       +--> [yfinance Service (Single & Batch Download)]
```

### 2.2 Threat Modeling (Metode STRIDE)
| Kategori STRIDE | Skenario Risiko | Strategi Mitigasi |
| :--- | :--- | :--- |
| **Spoofing / Unauthorized Access** | Pihak luar mengakses endpoint API tanpa izin. | Header wajib **`X-API-Key`** pada semua endpoint `/api/v1/*` (`403 Forbidden` jika salah/kosong). |
| **Tampering** | Penyerang memanipulasi parameter (misal `iterations=10000000` atau ticker injeksi). | Validasi Pydantic (`ge=100, le=2000`, `gt=0`) + **whitelist 29 bank BEI & 3 indeks**. |
| **Denial of Service (DoS)** | *Spam request* dengan ticker acak agar IP diblokir Yahoo atau CPU habis. | Whitelist ticker, **SlowAPI** (*rate limiting* terpusat), cache server + *batch download* 1×, dan *stale-cache fallback*. |
| **Information Disclosure** | *Stack trace* atau skema internal bocor di produksi. | `docs_url=None`, `openapi_url=None` di `APP_ENV=production` + *global exception handler* generik. |
| **MITM** | Penyadapan trafik pada jaringan publik. | Wajib HTTPS (Render & GitHub Pages), `usesCleartextTraffic="false"` pada release Android, dan `--obfuscate` pada release APK. |

---

## 3. Secure Implementation, Testing & CI/CD

* **Backend (`backend/app/`):** `core/banks.py`, `core/config.py`, `core/security.py`, `core/limiter.py`, `services/market_data.py`, `services/math_engine.py`, `services/risk_engine.py`, `services/interpretation.py`, `routers/` (`banks.py`, `market.py`, `profiler.py`, `risk.py`), `schemas/`.
* **Frontend (`frontend/lib/`):** `core/constants/app_identity.dart`, `core/constants/api_constants.dart`, `core/cache/local_cache_service.dart`, `core/network/dio_client.dart`, `data/models/`, `data/repositories/quant_repository.dart`, `presentation/screens/` (`cover_screen.dart`, `methodology_screen.dart`, `dashboard_screen.dart`), `presentation/widgets/`.
* **Pengujian & CI/CD (`.github/workflows/build-apk.yml`):**
  1. `backend-checks`: `pytest -v` (unit test rumus, whitelist bank, 403 API key, stale cache, quote & overview) + `bandit -r app` (SAST).
  2. `frontend-checks`: `flutter analyze` + `flutter test` (Cover Screen, model contract, `ProfilerView`).
  3. `build-apk`: Release APK ter-obfuscate (`--obfuscate --split-debug-info`) dengan injeksi `API_BASE_URL` dan `API_KEY`.
  4. `build-web` & `deploy-web`: Deploy Flutter Web statis otomatis ke GitHub Pages.
* **Reproducible Experiment (`backend/scripts/run_experiment.py`):** Menjalankan percobaan terukur (`seed=42`) pada 5 bank utama (`BBCA`, `BBRI`, `BMRI`, `BBNI`, `BRIS`) dan 3 indeks pembanding (`^JKSE`, `^JKLQ45`, `^JKII`), termasuk uji validitas *backtest* VaR, lalu menyimpan laporan ke `docs/hasil-percobaan.md`.
