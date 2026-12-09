# QuantStat Bank

Aplikasi analisis risiko dan statistika pasar keuangan khusus **saham perbankan Indonesia (BEI)** secara ***near-realtime*** berbasis data Yahoo Finance (`yfinance`) menggunakan **Flutter** (Android & Web) dan **Python FastAPI**.

* Cetak biru arsitektur & SSDLC: [`docs/quanstat-app-context.md`](docs/quanstat-app-context.md)
* Laporan hasil percobaan & pembahasan: [`docs/hasil-percobaan.md`](docs/hasil-percobaan.md)

---

## Cakupan Aset (29 Bank BEI + 3 Indeks Pembanding)

Seluruh aset ditampilkan dengan **nama populer bank**, **nama resmi emiten (PT)**, kategori, dan **kode ticker** sebagai identitas:
* **BUMN / Afiliasi (5):** Bank BRI (`BBRI.JK`), Bank Mandiri (`BMRI.JK`), Bank BNI (`BBNI.JK`), Bank BTN (`BBTN.JK`), Bank Raya (`AGRO.JK`)
* **Swasta Nasional (12):** Bank BCA (`BBCA.JK`), CIMB Niaga (`BNGA.JK`), OCBC Indonesia (`NISP.JK`), Bank Danamon (`BDMN.JK`), Panin Bank (`PNBN.JK`), Bank Mega (`MEGA.JK`), PermataBank (`BNLI.JK`), Maybank Indonesia (`BNII.JK`), KB Bank (`BBKP.JK`), SMBC Indonesia / BTPN (`BTPN.JK`), Bank Sinarmas (`BSIM.JK`), Bank Mayapada (`MAYA.JK`)
* **Syariah (4):** BSI (`BRIS.JK`), BTPN Syariah (`BTPS.JK`), Panin Dubai Syariah (`PNBS.JK`), Bank Aladin Syariah (`BANK.JK`)
* **BPD / Daerah (3):** Bank BJB (`BJBR.JK`), Bank Jatim (`BJTM.JK`), Bank Banten (`BEKS.JK`)
* **Bank Digital (5):** Bank Jago (`ARTO.JK`), Bank Neo Commerce (`BBYB.JK`), Allo Bank (`BBHI.JK`), Amar Bank (`AMAR.JK`), MNC Bank (`BABP.JK`)
* **Pembanding Pasar (3):** IHSG (`^JKSE`), Indeks LQ45 (`^JKLQ45`), Jakarta Islamic Index / JII (`^JKII`)

---

## Fitur Fase 1

* **Sampul Depan (HCI):** Halaman sampul dengan *loading buffer* bertahap (cek cache lokal, *warmup* server, persiapan katalog 29 bank), indikator status server, identitas akademik terpusat di `frontend/lib/core/constants/app_identity.dart`, serta akses ke halaman **Tentang & Metodologi**.
* **Tab 1 — Ringkasan Sektor Perbankan (*Near-Realtime*):** Tabel perbandingan 29 bank BEI (harga terkini, perubahan harian, *annualized return*, volatilitas, *Sharpe Ratio* vs BI-Rate $6{,}00\%$, dan VaR 95%) dengan filter kategori, pengurutan, auto-refresh, serta **cache 2 lapis** (cache lokal perangkat + *batch download* server).
* **Tab 2 — Modul 1 (Bank Statistical Profiler):** Kartu harga *near-realtime* + sparkline intraday + stempel waktu `WIB` & status bursa BEI, metrik deskriptif lengkap, uji normalitas (Shapiro-Wilk / Jarque-Bera), grafik harga historis, histogram + kurva Distribusi Normal, *QQ-Plot*, serta kartu **Interpretasi & Kesimpulan** otomatis.
* **Tab 3 — Modul 2 (VaR & Monte Carlo Simulator):** Kalkulator *Historical VaR*, *Parametric VaR*, dan *CVaR* dalam Rupiah (90%, 95%, 99%), simulasi *Geometric Brownian Motion* (hingga 2.000 jalur) dengan pita `P5`/`P50`/`P95`, serta interpretasi risiko otomatis.

---

## Struktur & Konteks File

```text
QuantStat/
├── backend/
│   ├── .python-version              # Versi Python (3.12.8) untuk Render
│   ├── .env.example                 # Contoh environment variable lokal
│   ├── requirements.txt             # Dependensi Python (FastAPI, scipy, yfinance, slowapi)
│   ├── scripts/
│   │   └── run_experiment.py        # Skrip percobaan (seed=42) → docs/hasil-percobaan.md
│   ├── app/
│   │   ├── main.py                  # Entrypoint FastAPI, CORS, Rate Limiter, Exception Handler
│   │   ├── core/
│   │   │   ├── banks.py             # Katalog & whitelist 29 bank BEI + 3 indeks pembanding
│   │   │   ├── config.py            # APP_ENV, API_SECRET_KEY, RISK_FREE_RATE, cache TTLs
│   │   │   ├── limiter.py           # Instance SlowAPI Limiter terpusat
│   │   │   └── security.py          # Validasi header X-API-Key
│   │   ├── routers/                 # banks.py, market.py, profiler.py, risk.py
│   │   ├── schemas/                 # Skema Pydantic request & response
│   │   └── services/                # market_data.py, math_engine.py, risk_engine.py, interpretation.py
│   └── tests/                       # Unit & API tests (pytest)
├── frontend/
│   └── lib/
│       ├── main.dart                # Entrypoint (CoverScreen) & tema global
│       ├── core/
│       │   ├── cache/local_cache_service.dart # Cache lokal (dart:io Android / localStorage Web)
│       │   ├── constants/
│       │   │   ├── api_constants.dart         # Base URL & API_KEY via --dart-define
│       │   │   └── app_identity.dart          # Placeholder identitas kelompok/UAS (edit di sini)
│       │   └── network/dio_client.dart        # Konfigurasi Dio, timeout 60s, header X-API-Key
│       ├── data/
│       │   ├── models/              # Model JSON (sinkron dengan backend/app/schemas/)
│       │   └── repositories/        # QuantRepository + cache lokal
│       └── presentation/
│           ├── screens/             # cover_screen.dart, methodology_screen.dart, dashboard_screen.dart
│           └── widgets/             # bank_selector.dart, live_quote_card.dart, sector_overview_view.dart,
│                                    # insight_card.dart, profiler_view.dart, risk_view.dart
├── docs/
│   ├── quanstat-app-context.md      # Cetak biru SSDLC & spesifikasi fitur
│   └── hasil-percobaan.md           # Laporan percobaan & pembahasan empiris
├── render.yaml                      # Render Blueprint untuk deploy Backend FastAPI
└── .github/workflows/build-apk.yml  # CI/CD: pytest, bandit, flutter analyze/test, APK & GitHub Pages
```

---

## Menjalankan Secara Lokal (Development)

### 1. Backend (FastAPI)
```bash
cd backend
python -m venv venv
# Windows PowerShell:
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
*Mode `development` otomatis memakai fallback `API_SECRET_KEY` bawaan sehingga tidak perlu konfigurasi tambahan di lokal.*

### 2. Frontend (Flutter)
```bash
cd frontend
flutter pub get
flutter run
```
*Otomatis mengarah ke `http://10.0.2.2:8000/api/v1` pada Android Emulator dan `http://127.0.0.1:8000/api/v1` pada Web/Desktop.*

### 3. Menjalankan Ulang Skrip Percobaan
```bash
cd backend
.\venv\Scripts\python.exe scripts/run_experiment.py
```
Skrip ini akan memperbarui `docs/hasil-percobaan.md` menggunakan data terbaru dari Yahoo Finance (`seed=42`).

---

## Cara Pembaruan Aplikasi (Update Guide)

1. **Mengisi Identitas Kelompok di Sampul:** Edit `frontend/lib/core/constants/app_identity.dart`.
2. **Ubah Tampilan UI saja:** Edit file di `frontend/lib/presentation/`, lalu jalankan `flutter analyze && flutter test`.
3. **Ubah Logika / Skema API:** Edit `backend/app/`, sinkronkan model di `frontend/lib/data/models/`, lalu jalankan:
   ```bash
   cd backend && pytest -v && bandit -r app
   cd frontend && flutter analyze && flutter test
   ```
4. **Deploy Pembaruan (CI/CD):** Commit dan push ke `master` atau `main`. GitHub Actions otomatis memverifikasi backend & frontend, membangun Release APK (`Artifacts → quantstat-release-apk`), men-deploy Web ke GitHub Pages, dan Render otomatis melakukan redeploy backend.

---

## Konfigurasi Produksi (Render & GitHub)

* **Render (`quantstat-api`):**
  * `APP_ENV=production` (mematikan `/docs`, `/redoc`, `/openapi.json`).
  * `API_SECRET_KEY` (auto-generate oleh Render).
  * `ALLOWED_ORIGINS` (isi origin GitHub Pages, misal `https://<username>.github.io`).
  * `RISK_FREE_RATE=0.06` (BI-Rate standar 6,00%).
  * `CACHE_TTL_SECONDS=300`, `QUOTE_CACHE_TTL_SECONDS=60`, `OVERVIEW_CACHE_TTL_SECONDS=300`.
* **GitHub Repository (`Settings → Secrets and variables → Actions`):**
  * **Secret `API_KEY`:** Salin nilai `API_SECRET_KEY` dari Render Environment.
  * **Variable `API_BASE_URL`:** URL backend Render + `/api/v1` (misal `https://quantstat-api.onrender.com/api/v1`).
