# QuantStat

Aplikasi analisis risiko dan statistika pasar keuangan berbasis data historis Yahoo Finance (`yfinance`) menggunakan **Flutter** (Android & Web) dan **Python FastAPI**.

Cetak biru arsitektur dan spesifikasi lengkap tersedia di [`docs/quanstat-app-context.md`](docs/quanstat-app-context.md).

---

## Fitur Fase 1 (MVP)

* **Modul 1 — Stock Statistical Profiler:**
  * Statistika deskriptif (*Mean Return*, *Annualized Return*, Volatilitas harian & tahunan, *Sharpe Ratio*, *Skewness*, *Excess Kurtosis*, Min/Max, Kuartil Q1/Median/Q3).
  * Uji Normalitas (Shapiro-Wilk / Jarque-Bera) beserta interpretasi otomatis.
  * Visualisasi grafik harga historis, histogram *daily return* dengan kurva Distribusi Normal teoritis, serta *QQ-Plot*.
* **Modul 2 — VaR & Monte Carlo Simulator:**
  * Perhitungan *Historical VaR*, *Parametric VaR*, dan *CVaR / Expected Shortfall* (90%, 95%, 99%).
  * Simulasi *Geometric Brownian Motion* (GBM) hingga 2.000 iterasi dengan pita persentil `P5`, `P50`, dan `P95`.

---

## Struktur & Konteks File

```text
QuantStat/
├── backend/
│   ├── .python-version              # Versi Python (3.12.8) untuk Render
│   ├── .env.example                 # Contoh environment variable lokal
│   ├── requirements.txt             # Dependensi Python (FastAPI, scipy, yfinance, slowapi)
│   ├── app/
│   │   ├── main.py                  # Entrypoint FastAPI, CORS, Rate Limiter, Exception Handler
│   │   ├── core/
│   │   │   ├── config.py            # Pengaturan APP_ENV, API_SECRET_KEY, ALLOWED_ORIGINS
│   │   │   ├── limiter.py           # Instance SlowAPI Limiter terpusat
│   │   │   └── security.py          # Validasi header X-API-Key
│   │   ├── routers/
│   │   │   ├── profiler.py          # Endpoint GET /api/v1/profiler/{ticker}
│   │   │   └── risk.py              # Endpoint POST /api/v1/risk/simulate
│   │   ├── schemas/                 # Skema Pydantic request & response
│   │   └── services/                # market_data.py (yfinance + cache), math_engine.py, risk_engine.py
│   └── tests/                       # Unit & API tests (pytest)
├── frontend/
│   └── lib/
│       ├── main.dart                # Entrypoint & tema global (ThemeData)
│       ├── core/
│       │   ├── constants/api_constants.dart  # Base URL & API_KEY via --dart-define
│       │   └── network/dio_client.dart       # Konfigurasi Dio, timeout, header X-API-Key
│       ├── data/
│       │   ├── models/              # Model JSON (harus sinkron dengan backend/app/schemas/)
│       │   └── repositories/        # QuantRepository untuk pemanggilan API
│       └── presentation/
│           ├── screens/dashboard_screen.dart # Layout utama, TabBar, form input & validasi
│           └── widgets/
│               ├── profiler_view.dart        # UI & grafik Modul 1
│               └── risk_view.dart            # UI & grafik Modul 2
├── docs/quanstat-app-context.md     # Cetak biru SSDLC & spesifikasi fitur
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

---

## Cara Pembaruan Aplikasi (Update Guide)

1. **Ubah Tampilan UI saja:**
   * Edit file di `frontend/lib/main.dart`, `dashboard_screen.dart`, `profiler_view.dart`, atau `risk_view.dart`.
   * Uji di lokal dengan `flutter analyze` dan `flutter test`.
2. **Ubah Logika / Skema API:**
   * Edit `backend/app/services/` atau `backend/app/schemas/`.
   * **Wajib sinkronkan** model terkait di `frontend/lib/data/models/`.
   * Perbarui test di `backend/tests/` dan `frontend/test/widget_test.dart`, lalu jalankan:
     ```bash
     # Backend
     cd backend && pytest -v && bandit -r app

     # Frontend
     cd frontend && flutter analyze && flutter test
     ```
3. **Deploy Pembaruan (CI/CD):**
   * Commit dan push ke branch `master` atau `main`.
   * **GitHub Actions** otomatis menjalankan `backend-checks` dan `frontend-checks`. Jika semua lulus:
     * Build **Release APK** (tersedia di **Actions → Artifacts → `quantstat-release-apk`**).
     * Build & deploy **Flutter Web** ke **GitHub Pages**.
   * **Render** otomatis melakukan redeploy backend FastAPI.

---

## Konfigurasi Produksi (Render & GitHub)

* **Render (`quantstat-api`):**
  * `APP_ENV=production` (mematikan `/docs`, `/redoc`, `/openapi.json`).
  * `API_SECRET_KEY` (auto-generate oleh Render).
  * `ALLOWED_ORIGINS` (isi dengan origin GitHub Pages, misal `https://<username>.github.io`).
* **GitHub Repository (`Settings → Secrets and variables → Actions`):**
  * **Secret `API_KEY`:** Salin nilai `API_SECRET_KEY` dari Render Environment.
  * **Variable `API_BASE_URL`:** URL backend Render + `/api/v1` (misal `https://quantstat-api.onrender.com/api/v1`).
