# QuantStat — Cetak Biru Perancangan & SSDLC Aplikasi Analisis Statistika Keuangan

**Tech Stack:** Flutter (Android, Web, Desktop) + Python FastAPI + `yfinance`  
**Prioritas Platform:** Android (Fase 1), dilanjutkan Web & Desktop  
**Fokus Fitur Awal:** Modul 1 (Statistical Profiler) & Modul 2 (VaR & Monte Carlo Simulator)

---

## 0. Ringkasan Proyek & Pemetaan Materi Statistika

**QuantStat** adalah aplikasi analisis risiko dan statistik pasar keuangan berbasis data historis dari Yahoo Finance (`yfinance`). Data harga penutupan yang disesuaikan (*Adjusted Close*) diubah menjadi imbal hasil harian (*Daily Return*):

$$R_t = \frac{P_t - P_{t-1}}{P_{t-1}}$$

### Cakupan Modul & Roadmap Materi
| Fase | Modul | Materi Probabilitas & Statistika | Penerapan pada Aplikasi |
| :--- | :--- | :--- | :--- |
| **Fase 1 (MVP)** | **Modul 1: Stock Statistical Profiler** | Statistika Deskriptif (Mean, Varians, Standar Deviasi, Kuartil, *Skewness*, *Kurtosis*), Distribusi Normal, Uji Normalitas | Profil risiko & imbal hasil (*Expected Return*, Volatilitas tahunan $\sigma \times \sqrt{252}$, *Sharpe Ratio*), histogram distribusi, *QQ-Plot*, dan uji Shapiro-Wilk / Jarque-Bera. |
| **Fase 1 (MVP)** | **Modul 2: VaR & Monte Carlo Simulator** | Probabilitas, Distribusi Kontinu ($Z$-score), *Confidence Interval*, Simulasi Stokastik | Kalkulator *Parametric VaR*, *Historical VaR*, *CVaR* (*Expected Shortfall*), serta simulasi *Geometric Brownian Motion* hingga 1.000 skenario proyeksi harga. |
| **Fase 2** | **Modul 3: Hypothesis Lab** | Pengujian Hipotesis (Uji-$t$ 1 & 2 Sampel, *p-value*), *One-Way ANOVA* (Uji-$F$) | Pengujian signifikansi performa antar 2 saham/periode (A/B Tester) dan perbandingan performa lintas sektor/banyak saham. |
| **Fase 2** | **Modul 4: Correlation & CAPM Analyzer** | Korelasi Pearson/Spearman, Regresi Linear ($R^2$) | Matriks *heatmap* korelasi diversifikasi portofolio serta perhitungan Beta ($\beta$) dan Alpha ($\alpha$) saham terhadap indeks acuan (`^JKSE` / `^GSPC`). |
| **Fase 2** | **Modul 5: Market Pattern Probability** | Peluang Bersyarat $P(A \mid B)$, Teorema Bayes | Estimasi probabilitas historis pola pergerakan harga, misal $P(\text{Naik}_{t+1} \mid \text{Turun}_t)$ atau peluang *rebound* setelah koreksi ekstrem. |

---

## 1. Requirements Engineering

### 1.1 Functional Requirements (FR) — Fase 1 (Modul 1 & 2)
* **FR-01 (Input & Validasi Aset):** Pengguna dapat mencari atau memasukkan kode ticker saham/aset (contoh: `BBCA.JK`, `AAPL`, `BTC-USD`) serta memilih rentang waktu historis (`1Y`, `3Y`, `5Y`, `MAX`).
* **FR-02 (Statistical Profiler — Modul 1):** Sistem menghitung dan menampilkan *Expected Return* (harian & tahunan), Volatilitas tahunan, *Sharpe Ratio*, *Skewness*, *Kurtosis*, serta hasil Uji Normalitas (Shapiro-Wilk / Jarque-Bera) lengkap dengan interpretasi otomatis berbahasa awam.
* **FR-03 (Visualisasi Distribusi — Modul 1):** Sistem menampilkan grafik garis harga historis, histogram *daily return* yang ditumpuk kurva Distribusi Normal teoritis, serta *QQ-Plot*.
* **FR-04 (Kalkulator VaR & CVaR — Modul 2):** Pengguna memasukkan nominal modal investasi dan tingkat kepercayaan ($90\%$, $95\%$, atau $99\%$), lalu sistem menghitung *Parametric VaR*, *Historical VaR*, dan *CVaR*.
* **FR-05 (Simulasi Monte Carlo — Modul 2):** Pengguna memilih horizon proyeksi (30–90 hari) dan jumlah iterasi simulasi (maksimal 1.000 jalur), lalu sistem menampilkan grafik proyeksi beserta batas *Confidence Interval* (persentil ke-5, median/persentil ke-50, dan persentil ke-95).

### 1.2 Non-Functional Requirements (NFR)
* **Performance:** Waktu respons API Modul 1 maksimal $1{,}5$ detik; simulasi Monte Carlo (1.000 iterasi) maksimal $3$ detik dengan bantuan *caching*.
* **Scalability & Maintainability:** Menggunakan arsitektur *Clean Architecture* berbasis fitur (*feature-first*) agar penambahan Modul 3–5 tidak mengganggu kode yang sudah berjalan.
* **Multi-Platform Compatibility:** Satu basis kode Flutter yang dioptimalkan untuk Android terlebih dahulu, namun memiliki *layout* adaptif untuk Web dan Desktop.
* **Availability & Resilience:** Sistem tetap stabil meski Yahoo Finance melakukan pembatasan akses (*rate-limiting*) melalui mekanisme *cache fallback*.

### 1.3 Security Requirements (SR)
* **SR-01 (Input Sanitization):** Seluruh input (ticker, rentang tanggal, nominal modal, jumlah iterasi) wajib divalidasi ketat di sisi *client* dan *server*.
* **SR-02 (Resource Protection / Anti-DoS):** Pembatasan ketat jumlah iterasi Monte Carlo serta penerapan *Rate Limiting* per alamat IP guna mencegah serangan kelelahan sumber daya (*resource exhaustion*).
* **SR-03 (Data in Transit):** Seluruh komunikasi antara aplikasi Flutter dan Backend FastAPI wajib terenkripsi menggunakan HTTPS (TLS 1.2/1.3).
* **SR-04 (Disclaimer & Compliance):** Menampilkan *financial disclaimer* secara jelas bahwa aplikasi merupakan sarana edukasi dan analisis statistik, bukan nasihat investasi resmi.

---

## 2. Secure Architecture & Design

### 2.1 Arsitektur Sistem Modular (Client-Server)
Pemisahan antara Frontend dan Backend memastikan pustaka komputasi Python (`numpy`, `scipy`, `pandas`, `yfinance`) berjalan optimal di server tanpa membebani perangkat Android.

```text
[Flutter App: Android (Prioritas) / Web / Desktop]
       |  (HTTPS / REST JSON)
       v
[API Gateway / Reverse Proxy (Nginx / Cloudflare)] --> Rate Limiting & TLS
       |
       v
[Python FastAPI Backend]
  |-- /api/v1/profiler     (Modul 1: Deskriptif & Distribusi)
  |-- /api/v1/risk         (Modul 2: VaR & Monte Carlo)
  |-- /api/v1/hypothesis   (Reserved: Modul 3)
  |-- /api/v1/portfolio    (Reserved: Modul 4)
  +-- /api/v1/probability  (Reserved: Modul 5)
       |
       +--> [Redis / SQLite Cache] (TTL 15-60 menit untuk data yfinance)
       +--> [yfinance Service]     (Ambil data eksternal jika cache kosong)
```

### 2.2 Threat Modeling (Metode STRIDE)
| Kategori STRIDE | Skenario Risiko | Strategi Mitigasi |
| :--- | :--- | :--- |
| **Tampering** | Penyerang memanipulasi parameter API, misalnya mengirim `iterations=10000000` pada simulasi Monte Carlo. | Validasi skema ketat menggunakan **Pydantic** (misal: `ge=100, le=2000` untuk iterasi dan `gt=0` untuk modal). |
| **Denial of Service (DoS)** | *Spam request* dengan ticker acak untuk memicu blokir IP oleh Yahoo Finance atau menghabiskan CPU server. | Penerapan **SlowAPI** (*rate limiting*), **Redis Cache**, serta pembatasan *concurrency* di server. |
| **Information Disclosure** | *Stack trace* error Python bocor ke respons API saat ticker tidak ditemukan atau terjadi *bug*. | Mematikan mode *debug* di produksi dan menerapkan *global exception handler* dengan pesan error generik. |
| **Spoofing / MITM** | Penyadapan trafik API saat pengguna memakai Wi-Fi publik di perangkat Android. | Wajib HTTPS, menonaktifkan *cleartext traffic* di Android, serta opsi *Certificate Pinning* pada versi produksi. |

---

## 3. Secure Implementation

### 3.1 Backend (Python + FastAPI)
* **Pemisahan Tanggung Jawab (*Separation of Concerns*):**
  * `routers/` : Definisi *endpoint* dan validasi input Pydantic.
  * `services/math_engine.py` : Logika perhitungan probabilitas & statistika murni (`numpy`, `scipy`).
  * `services/market_data.py` : Lapisan isolasi pengambilan data `yfinance` + integrasi *caching*.
* **Validasi Ticker:** Terapkan Regex ketat `^[A-Za-z0-9.\-^]{1,12}$` untuk menolak karakter injeksi atau format tidak valid.
* **Efisiensi Komputasi:** Gunakan operasi matriks tervektorisasi (`numpy`) untuk simulasi Monte Carlo agar eksekusi cepat dan hemat memori.
* **Manajemen Rahasia:** Simpan konfigurasi sensitif (URL Redis, API Key di masa depan) di file `.env` dan pastikan terdaftar di `.gitignore`.

### 3.2 Frontend (Flutter)
* **Arsitektur:** *Feature-First Clean Architecture* (`features/profiler/`, `features/risk_simulator/`) dengan *state management* **Riverpod** atau **Bloc**.
* **Visualisasi Grafik:** Menggunakan `fl_chart` (ringan, *open-source*, mendukung Android, Web, dan Desktop secara konsisten).
* **Keamanan Khusus Android:**
  * Atur `android:usesCleartextTraffic="false"` pada `AndroidManifest.xml`.
  * Aktifkan *code obfuscation* saat *build* rilis (`flutter build apk --obfuscate --split-debug-info=build/debug-info`) untuk mempersulit *reverse engineering*.

---

## 4. Security Testing & Verification

1. **Statistical Accuracy Testing (Unit Test):** Menggunakan `pytest` untuk memverifikasi akurasi perhitungan Mean, Volatilitas, VaR, dan Uji Normalitas terhadap *dataset* statis yang telah divalidasi secara manual (Excel / R).
2. **SAST (*Static Application Security Testing*):** Menjalankan **Bandit** pada kode Python dan `dart analyze` pada kode Flutter untuk mendeteksi pola kode tidak aman sebelum *merge*.
3. **SCA (*Software Composition Analysis*):** Menjalankan **pip-audit** (Python) serta memantau dependensi di `pubspec.yaml` secara berkala guna mendeteksi kerentanan (CVE) pada pustaka pihak ketiga.
4. **API Fuzzing & Load Testing:** Menguji *endpoint* `/api/v1/risk` menggunakan **Locust** atau **k6** dengan data ekstrem (ticker kosong, modal negatif, puluhan *request* bersamaan) untuk memastikan stabilitas server.

---

## 5. Secure Deployment & Release (CI/CD)

### 5.1 Backend Deployment
* Kemas FastAPI ke dalam **Docker** menggunakan *base image* minimal (`python:3.11-slim`).
* Jalankan kontainer menggunakan **non-root user** untuk meminimalkan dampak jika terjadi kompromi kontainer.
* Deploy ke layanan *cloud* (Render, Railway, atau VPS dengan Nginx + SSL Let's Encrypt).

### 5.2 Flutter Release Pipeline (GitHub Actions)
* **Automated Checks:** Setiap *push* ke *branch* `main` otomatis menjalankan `pytest`, `bandit`, `flutter analyze`, dan `flutter test`.
* **Prioritas 1 (Android):** *Build* `.apk` (pengujian internal) atau `.aab` (Google Play Store) dengan *Android Keystore* yang disimpan terenkripsi di **GitHub Secrets**.
* **Prioritas 2 (Web & Desktop):** *Build* `flutter build web` (deploy ke Vercel/Netlify/Firebase Hosting) dan `flutter build windows` setelah tata letak responsif layar lebar selesai disesuaikan.

---

## 6. Maintenance Plan & Future Works

### 6.1 Maintenance Plan
* **Antisipasi Perubahan `yfinance`:** Karena `yfinance` bersifat *unofficial*, struktur responnya dapat berubah sewaktu-waktu. Dengan mengisolasinya di `market_data.py`, migrasi ke penyedia data resmi (seperti Alpha Vantage, Polygon, atau Twelve Data) dapat dilakukan tanpa mengubah logika statistika maupun aplikasi Flutter.
* **Monitoring & Logging:** Menggunakan *structured logging* (format JSON) untuk memantau latensi *endpoint*, *cache hit ratio*, dan lonjakan error (HTTP 4xx/5xx).
* **Patching Rutin:** Pembaruan berkala untuk dependensi Python (`yfinance`, `fastapi`, `scipy`) dan SDK Flutter setiap bulan.

### 6.2 Future Works (Roadmap Pengembangan Berkelanjutan)
* **Fase 2 — Ekspansi Modul Statistika:** Implementasi **Modul 3 (Hypothesis Lab: Uji-$t$ & ANOVA)**, **Modul 4 (Correlation Heatmap & CAPM Beta)**, dan **Modul 5 (Conditional Probability & Teorema Bayes)**.
* **Fase 3 — Autentikasi & Personalisasi:** Menambahkan sistem akun pengguna (JWT / OAuth2 + `flutter_secure_storage`) untuk menyimpan *watchlist* saham favorit dan riwayat simulasi.
* **Fase 4 — Ekspor Laporan:** Fitur ekspor hasil perhitungan statistika beserta grafiknya ke format **PDF** dan **CSV** langsung dari aplikasi untuk kebutuhan laporan akademik maupun riset pribadi.