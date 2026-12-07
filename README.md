# FaceAttend Pro — Modern Face Recognition Attendance System

Sistem absensi berbasis pengenalan wajah modern yang dimigrasi dan dikembangkan secara terstruktur dari aplikasi monolith Flask/CSV lama menjadi arsitektur **Golang + Vue.js 3 + MySQL** yang aman, modular, dan siap produksi.

---

## Arsitektur Sistem

```
┌───────────────────────────┐      REST API (JWT)       ┌──────────────────────────────────┐
│   Vue.js 3 + Vite SPA     │ ◄───────────────────────► │      Golang Backend (Gin)        │
│  Tailwind · Pinia · Chart │    /api/v1/* (Port 8080)  │  • JWT + Revocation + RBAC       │
│  Webcam + Live Detection  │                           │  • bcrypt (+ legacy scrypt upg.) │
└───────────────────────────┘                           │  • Native Go Euclidean Distance  │
                                                        │  • AES-256-GCM Biometric Vault   │
                                                        │  • Reports, CSV & Excel (.xlsx)  │
                                                        └───────────┬────────────┬─────────┘
                                                                    │            │
                                           Internal HTTP (API Key)  │            │ GORM ORM
                                           127.0.0.1:8001           ▼            ▼
                                                        ┌──────────────────┐  ┌──────────────────┐
                                                        │ Face Inference   │  │ MySQL / MariaDB  │
                                                        │ Service (Python) │  │  • roles         │
                                                        │ • dlib ResNet v1 │  │  • users         │
                                                        │ • 128-d vector   │  │  • face_encodings│
                                                        │ • 68-pt landmark │  │  • attendances   │
                                                        │ • Quality &      │  │  • settings      │
                                                        │   Anti-Spoofing  │  │  • activity_logs │
                                                        └──────────────────┘  │  • revoked_tokens│
                                                                              └──────────────────┘
```

### Catatan Transparansi Teknologi Face Recognition

Sistem lama menggunakan `face_recognition` (`dlib_face_recognition_resnet_model_v1`) yang menghasilkan embedding **128 dimensi (`float64`)** dengan threshold Euclidean Distance **0.45**.

Setelah evaluasi teknis (terdokumentasi lengkap pada [docs/LEGACY_AUDIT_AND_MIGRATION_PLAN.md](docs/LEGACY_AUDIT_AND_MIGRATION_PLAN.md)):
- Model ONNX publik di Go (ArcFace, MobileFaceNet, SFace, FaceNet) berada pada ruang vektor yang berbeda sehingga **tidak kompatibel** dengan seluruh file `encodings/*.pkl` lama.
- Oleh karena itu, arsitektur menggunakan:
  1. **Golang** sebagai **backend utama** (seluruh REST API, autentikasi, otorisasi, database MySQL, enkripsi AES-256-GCM, **pencocokan Euclidean Distance native di Go**, anti-duplikasi, ekspor CSV/Excel, dan audit log).
  2. **Python (`face-service/`, FastAPI + `dlib-bin` + `face_recognition_models` + OpenCV)** sebagai **microservice khusus inference internal** (`127.0.0.1:8001`, diproteksi `X-Internal-API-Key`) untuk deteksi wajah, validasi kualitas gambar, analisis anti-spoofing/liveness (EAR, tekstur, multi-frame motion), dan ekstraksi embedding 128-d yang **100% kompatibel** dengan encoding proyek lama.
  3. **Vue.js 3** sebagai **frontend utama**.

---

## Struktur Direktori

```
d:\project/
├── backend/                     # Backend Utama (Golang + Gin + GORM + MySQL)
│   ├── cmd/
│   │   ├── server/main.go       # Entrypoint HTTP server
│   │   ├── migrate/main.go      # Runner migrasi skema SQL & seed admin
│   │   └── migrate-legacy/      # Tool migrasi data lama (users.json, *.pkl, CSV)
│   ├── config/                  # Konfigurasi environment
│   ├── internal/
│   │   ├── database/            # Koneksi MySQL, migration runner, seeder
│   │   ├── dto/                 # Request/Response DTO & validator tags
│   │   ├── handler/             # HTTP handlers + integration tests
│   │   ├── middleware/          # JWT, RBAC, CORS, Rate Limit, Error Handler
│   │   ├── model/               # Model GORM
│   │   ├── repository/          # Layer akses database MySQL
│   │   ├── routes/              # Registrasi route /api/v1/*
│   │   └── service/             # Business logic & unit tests
│   ├── migrations/              # SQL migration up/down
│   ├── pkg/                     # JWT, bcrypt/scrypt, Euclidean distance, AES-GCM, pickle parser
│   ├── .env.example
│   ├── Dockerfile
│   └── go.mod
├── face-service/                # Internal Face Inference Microservice (Python FastAPI + dlib)
│   ├── app/
│   │   ├── config.py
│   │   ├── engine.py            # dlib ResNet 128-d, quality scoring, liveness/anti-spoofing
│   │   ├── main.py              # FastAPI internal endpoints
│   │   └── schemas.py
│   ├── tests/test_engine.py     # Pytest suite
│   ├── .env.example
│   ├── Dockerfile
│   └── requirements.txt
├── frontend/                    # Frontend Utama (Vue.js 3 + Vite + Tailwind + Pinia + Chart.js)
│   ├── src/
│   │   ├── assets/
│   │   ├── components/          # ui/, charts/, camera/WebcamScanner.vue
│   │   ├── composables/         # useWebcam.js
│   │   ├── layouts/             # AppLayout.vue, AuthLayout.vue
│   │   ├── pages/               # 11 halaman SaaS modern (Light & Dark mode)
│   │   ├── router/              # Vue Router + Role-Based Guard
│   │   ├── services/            # Axios client & API endpoints
│   │   ├── stores/              # Pinia stores (auth, theme, toast)
│   │   └── utils/               # Date/time formatters & file download helpers
│   ├── .env.example
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── package.json
│   └── vite.config.js
├── docs/
│   └── LEGACY_AUDIT_AND_MIGRATION_PLAN.md
├── scripts/
│   └── start-dev.ps1            # Skrip cepat menjalankan semua service lokal di Windows
├── docker-compose.yml           # Deployment full-stack container
└── (file proyek lama dipertahankan utuh di root: app.py, users/, encodings/, templates/, dll.)
```

---

## Fitur Utama

- **Autentikasi & Keamanan**: JWT HS256 dengan token revocation saat logout (`revoked_tokens`), hashing password `bcrypt` (serta verifikasi transparan + auto-upgrade hash `scrypt` lama dari Flask), RBAC (`admin` & `student`), rate limiting endpoint sensitif, validasi input backend, proteksi SQL injection, enkripsi AES-256-GCM pada seluruh vektor embedding di database, serta audit `activity_logs`.
- **Anti-Buddy-Punching**: Backend tidak pernah mempercayai identitas yang dikirim dari frontend. Pada mode mahasiswa (`self`), wajah yang dikenali secara matematis harus cocok dengan akun JWT yang sedang login. Mode `kiosk` multi-pengguna khusus untuk admin jika diaktifkan di Pengaturan.
- **Face Registration**: Live webcam dengan deteksi real-time & bounding box, panduan posisi oval, validasi kualitas gambar (ketajaman, pencahayaan, ukuran wajah, posisi tengah), pengambilan 1–5 sampel wajah, serta dukungan registrasi ulang oleh Admin.
- **Attendance Camera**: Real-time face detection, ekstraksi embedding 128-d, Euclidean distance matching native di Go (default threshold `0.45`), anti-spoofing liveness check (Eye Aspect Ratio + analisis tekstur + gerakan multi-frame), status otomatis `present` vs `late`, absensi masuk & pulang, serta pencegahan absensi duplikat harian (`UNIQUE (user_id, attendance_date)`) + cooldown.
- **Dashboard & Laporan**: Dashboard Admin (KPI, grafik tren 14 hari, komposisi hari ini, aktivitas terbaru, log keamanan), Dashboard User, Manajemen Pengguna lengkap (CRUD, aktif/nonaktif, reset wajah, riwayat per pengguna), Riwayat Absensi (filter tanggal, nama, status, pagination), Rekap Bulanan, Export **CSV** & **Excel (`.xlsx`)**, Profil, Pengaturan Sistem, serta **Light & Dark Mode**.

---

## Dokumentasi Endpoint API (`/api/v1`)

| Method | Endpoint | Akses | Deskripsi |
| --- | --- | --- | --- |
| `GET` | `/api/v1/health` | Publik | Cek status Go backend, MySQL, dan Face Service |
| `POST` | `/api/v1/auth/login` | Publik (Rate-limited) | Login & dapatkan JWT token |
| `POST` | `/api/v1/auth/register` | Publik (Rate-limited) | Registrasi mahasiswa baru |
| `POST` | `/api/v1/auth/logout` | Auth | Logout & cabut JWT token (`jti`) |
| `GET` | `/api/v1/auth/me` | Auth | Profil pengguna login & status wajah |
| `PUT` | `/api/v1/auth/profile` | Auth | Perbarui profil pribadi |
| `PUT` | `/api/v1/auth/password` | Auth | Ubah password akun |
| `GET` | `/api/v1/dashboard/user` | Auth | Statistik & riwayat pribadi pengguna |
| `GET` | `/api/v1/dashboard/admin` | Admin | KPI, grafik 14 hari, absensi & log terbaru |
| `POST` | `/api/v1/faces/detect` | Auth | Deteksi wajah real-time, kualitas, & panduan |
| `POST` | `/api/v1/faces/register` | Auth | Simpan 1–5 embedding wajah terenkripsi |
| `GET` | `/api/v1/faces/status` | Auth | Status & metadata sampel wajah |
| `POST` | `/api/v1/attendances/check-in` | Auth (Rate-limited) | Absensi masuk berbasis pengenalan wajah |
| `POST` | `/api/v1/attendances/check-out` | Auth (Rate-limited) | Absensi pulang berbasis pengenalan wajah |
| `GET` | `/api/v1/attendances` | Auth | Riwayat absensi (filter tanggal, cari, status, pagination) |
| `GET` | `/api/v1/attendances/reports/monthly` | Admin | Rekap kehadiran bulanan per pengguna |
| `GET` | `/api/v1/attendances/export/csv` | Auth | Unduh laporan CSV |
| `GET` | `/api/v1/attendances/export/excel` | Auth | Unduh laporan Excel (`.xlsx`) |
| `GET/POST` | `/api/v1/users` | Admin | Daftar & tambah pengguna |
| `GET/PUT/DELETE` | `/api/v1/users/:id` | Admin | Detail, edit, & hapus pengguna |
| `PATCH` | `/api/v1/users/:id/toggle-status` | Admin | Aktifkan / nonaktifkan akun |
| `DELETE` | `/api/v1/users/:id/faces` | Admin | Reset data wajah pengguna |
| `GET` | `/api/v1/users/:id/attendances` | Admin | Riwayat absensi per pengguna |
| `GET/PUT` | `/api/v1/settings` | Admin | Baca & ubah konfigurasi sistem |
| `GET` | `/api/v1/activity-logs` | Admin | Lihat audit log aktivitas sistem |

---

## Panduan Instalasi & Menjalankan Lokal

### Prasyarat
1. **Go 1.24+** — Unduh dari https://go.dev/dl/
2. **Node.js 20+ (LTS)** — Unduh dari https://nodejs.org/
3. **MySQL 8.0+ atau MariaDB 10.6+** — Pastikan berjalan pada port `3306`
4. **Python 3.11–3.13** — Untuk microservice inference `face-service/`

### 1. Konfigurasi Environment
Salin seluruh file contoh `.env.example` menjadi `.env` (dan pastikan `FACE_SERVICE_API_KEY` sama antara `backend/.env` dan `face-service/.env`):
```powershell
Copy-Item backend\.env.example backend\.env
Copy-Item face-service\.env.example face-service\.env
Copy-Item frontend\.env.example frontend\.env
```

### 2. Migrasi Database & Migrasi Data Lama
Jalankan migrasi skema MySQL:
```powershell
cd backend
go run -buildvcs=false ./cmd/migrate
```

Migrasikan seluruh data dari proyek Flask lama (`users/users.json`, `encodings/*.pkl`, dan `attendance/attendance.csv` jika ada):
```powershell
cd backend
go run -buildvcs=false ./cmd/migrate-legacy
```
> Tool ini bersifat **idempoten** (aman dijalankan ulang tanpa duplikasi). Seluruh hash `scrypt` lama tetap dapat digunakan untuk login dan otomatis di-upgrade ke `bcrypt` saat pengguna login, sedangkan vektor 128-d dari `encodings/*.pkl` diparsing langsung di Go lalu dienkripsi AES-256-GCM ke tabel `face_encodings`.

### 3. Menjalankan Layanan
**Cara Cepat (Windows):**
```powershell
.\scripts\start-dev.ps1
```

**Atau Manual pada 3 Terminal:**
```powershell
# Terminal 1: Python Face Inference Service (port 8001)
cd face-service
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8001

# Terminal 2: Golang Backend API (port 8080)
cd backend
go mod tidy
go run -buildvcs=false ./cmd/server

# Terminal 3: Vue.js 3 Frontend (port 5173)
cd frontend
npm install
npm run dev
```

Buka browser di **http://localhost:5173**
- **Akun Admin Default**: `admin` / `admin123` (segera ubah melalui menu *Profil Saya* untuk produksi).

---

## Deployment dengan Docker Compose

```bash
docker compose up -d --build
```
- Frontend (Nginx + Reverse Proxy): `http://localhost:8088`
- Backend Go API: `http://localhost:8080/api/v1/health`
- MySQL 8.4: port `3306`
- Face Inference Service: jaringan internal Docker (`face-service:8001`)

---

## Pengujian (Testing)

```powershell
# Unit & Integration Tests Backend Golang (membutuhkan MySQL aktif)
cd backend
go test -v -buildvcs=false ./...

# Tests Face Inference Microservice (Python)
cd face-service
.\.venv\Scripts\python.exe -m pytest -v

# Verifikasi Build Produksi Frontend Vue.js 3
cd frontend
npm run build
```
