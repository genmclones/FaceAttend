# Audit Arsitektur Lama & Rencana Migrasi
## Modern Face Recognition Attendance System (Golang + Vue.js 3 + MySQL)

Dokumen ini merupakan hasil **Tahap 1 – Audit** terhadap source code proyek lama sebelum dilakukan migrasi bertahap ke arsitektur modern. Seluruh file lama dipertahankan hingga sistem pengganti berjalan dan terverifikasi penuh.

---

## 1. Inventaris Direktori & File Proyek Lama

| Path | Fungsi | Status pada Migrasi |
| --- | --- | --- |
| `app.py` (1.107 baris) | Aplikasi monolith Flask: routing HTML, API JSON, autentikasi sesi, pengolahan citra, penyimpanan `users.json`, `encodings/*.pkl`, dan `attendance/attendance.csv`. | Dipertahankan sementara sebagai referensi; digantikan oleh `backend/` (Go) + `face-service/` (Python inference). |
| `add_faces.py` (57 baris) | Skrip CLI desktop menggunakan OpenCV & `face_recognition` untuk menangkap beberapa sampel wajah via webcam lokal dan menyimpannya ke `encodings/<name>.pkl`. | Digantikan oleh halaman registrasi multi-sampel berbasis web Vue.js + API backend. |
| `users/users.json` | Penyimpanan datar akun pengguna (1 admin + 3 mahasiswa) dengan hash password Werkzeug `scrypt:32768:8:1$...`. | Dimigrasikan otomatis ke tabel MySQL `users` & `roles` (hash `scrypt` lama tetap dapat login lalu otomatis di-upgrade ke `bcrypt`). |
| `encodings/*.pkl` | 3 file pickle (`432322222.pkl`, `51422023.pkl`, `51422028.pkl`), masing-masing berisi Python `list` dengan 1 `numpy.ndarray` shape `(128,)`, dtype `<f8` (little-endian float64, 1.024 byte). | Dimigrasikan ke tabel MySQL `face_encodings` tanpa mengubah ruang vektor 128-d. |
| `attendance/` | Direktori target `attendance/attendance.csv` (saat audit, direktori kosong). | Skrip migrasi mendukung impor otomatis apabila `attendance/attendance.csv` ditemukan. |
| `templates/login.html` | Halaman login Bootstrap 5. | Digantikan oleh `frontend/src/pages/LoginPage.vue`. |
| `templates/register.html` | Halaman registrasi mahasiswa Bootstrap 5. | Digantikan oleh `frontend/src/pages/RegisterPage.vue`. |
| `templates/dashboard.html` | Dashboard pengguna & kamera absensi. | Digantikan oleh `UserDashboardPage.vue` & `AttendanceCameraPage.vue`. |
| `templates/add_face.html` | Halaman registrasi wajah via webcam browser. | Digantikan oleh `FaceRegistrationPage.vue`. |
| `templates/admin_panel.html` | Panel admin (daftar mahasiswa & polling absensi real-time). | Digantikan oleh `AdminDashboardPage.vue`, `UserManagementPage.vue`, `AttendanceHistoryPage.vue`, `AttendanceReportsPage.vue`, `SettingsPage.vue`. |
| `tugas_ml.sql`, `biodata.txt`, `kosong.txt` | File eksternal/catatan non-aplikasi (dump Laravel LMS & catatan pribadi). | Tidak disentuh / dipertahankan apa adanya. |

---

## 2. Analisis Mekanisme Proyek Lama

### A. Autentikasi & Otorisasi
- Menggunakan Flask cookie `session` dengan `SECRET_KEY = secrets.token_hex(16)` yang selalu berubah setiap server restart.
- Dua role: `admin` dan `student`.
- Hashing password menggunakan `werkzeug.security.generate_password_hash` (`scrypt:32768:8:1$<salt>$<hex>`).
- Akun tersimpan pada `users/users.json`:
  - `admin` (`ADMIN001`, role `admin`, `has_registered_face: false`)
  - `asal` (`51422028`, Muhammad Fahri Rizki, role `student`, `has_registered_face: true`)
  - `fahrizkii@student.gunadarma.ac.id` (`432322222`, Muhammad Fahri Rizki, role `student`, `has_registered_face: true`)
  - `nirmala` (`51422023`, fahri, role `student`, `has_registered_face: true`)

### B. Registrasi & Pengenalan Wajah
- Menggunakan library `face_recognition` (wrapper `dlib` HOG detector + `shape_predictor` + `dlib_face_recognition_resnet_model_v1`) yang menghasilkan embedding **128 dimensi (`float64`)**.
- Identifikasi menggunakan Euclidean Distance (`face_recognition.face_distance`) dengan `tolerance = 0.45`.
- Verifikasi jarak pasangan antar 3 file `.pkl` lama membuktikan keaslian vektor 128-d `dlib_face_recognition_resnet_model_v1`:
  - `dist(432322222.pkl, 51422023.pkl) = 0.341887`
  - `dist(51422023.pkl, 51422028.pkl) = 0.380859`
  - `dist(432322222.pkl, 51422028.pkl) = 0.468896`
- Cooldown default 30 menit berbasis pembacaan ulang seluruh file CSV.

### C. Temuan Masalah & Bug pada Proyek Lama
1. **Absensi Frontend Terputus (Simulasi Palsu)**: Pada `templates/dashboard.html` baris 663–671, tombol *"Absen Sekarang"* tidak pernah memanggil endpoint `/absen`; kode hanya menjalankan `setTimeout` 2 detik lalu menampilkan pesan sukses palsu.
2. **Inversi Warna RGB -> BGR (`app.py` baris 418 & 501)**: Gambar yang dibuka melalui `PIL.Image.convert('RGB')` sudah dalam format RGB, namun dikonversi lagi dengan `cv2.cvtColor(img_np, cv2.COLOR_RGB2BGR)` sebelum dikirim ke `face_recognition` (yang mengharapkan RGB), sehingga menurunkan akurasi deteksi & embedding.
3. **Template Hilang (`attendance.html`)**: Route `/riwayat` me-render `attendance.html` yang tidak pernah ada di folder `templates/` sehingga menghasilkan error `TemplateNotFound`.
4. **Deteksi Wajah Palsu & Multi-Foto Terbuang (`add_face.html`)**: Deteksi wajah client-side menggunakan `Math.random() > 0.3`, dan meskipun UI mengizinkan mengambil 5 gambar, hanya `capturedImages[0]` yang dikirim ke server.
5. **Tidak Ada Validasi Kualitas & Anti-Spoofing**: `image_quality_threshold: 0.6` didefinisikan di `DEFAULT_CONFIG` tetapi tidak pernah dipakai; tidak ada pengecekan blur, pencahayaan, ukuran wajah, atau liveness.
6. **Bug Timezone & Inkonsistensi CSV**: `check_new_attendance` membandingkan `datetime` naive dan timezone-aware (memicu `TypeError`). Header CSV tidak konsisten (`Nama` vs `NIM`), tanpa file locking (rawan race condition).
7. **Keamanan & Fitur Administrasi Terbatas**: Tidak ada JWT, rate limiting, audit log, transaksi database, validasi kecocokan identitas akun login saat absensi, edit pengguna, registrasi ulang wajah oleh admin, status hadir/terlambat, maupun halaman pengaturan.

---

## 3. Evaluasi Teknologi Face Recognition (Go Native ONNX vs Microservice Inference)

Sesuai ketentuan migrasi teknologi, evaluasi dilakukan sebelum memilih arsitektur inference:

1. **Evaluasi Go Native + ONNX Runtime (`onnxruntime_go`)**:
   - Model ONNX face recognition yang tersedia secara publik (InsightFace ArcFace / Buffalo_L 512-d, MobileFaceNet 128-d, SFace 128-d, FaceNet 512-d) menggunakan arsitektur dan ruang vektor yang **berbeda total** dengan `dlib_face_recognition_resnet_model_v1` (ResNet-34 128-d dengan alignment 5/68-titik dlib).
   - Euclidean Distance antara embedding ONNX dan embedding `encodings/*.pkl` lama **tidak kompatibel secara matematis** — seluruh data biometrik lama akan gagal dikenali.
   - Selain itu, `onnxruntime_go` dan wrapper `go-face` (CGO dlib) membutuhkan toolchain C++/CGO khusus platform dan tidak menyediakan model ONNX resmi yang bit-compatible dengan `dlib_face_recognition_resnet_model_v1`.

2. **Keputusan Arsitektur (Jujur & Kompatibel 100%)**:
   - **Backend Utama: Golang (Gin + GORM + MySQL)** — Menangani 100% REST API publik, autentikasi JWT, RBAC, password hashing (`bcrypt` + dukungan migrasi transparan `scrypt`), CRUD user, penyimpanan & proteksi data biometrik di MySQL, **Euclidean Distance matching & threshold (`0.45`) secara native di Go**, anti-duplikasi absensi, status hadir/terlambat, analitik, ekspor CSV/Excel, audit logs, rate limiting, dan settings.
   - **Face Inference Microservice: Python (FastAPI + `dlib-bin` + `face_recognition_models` + OpenCV)** — Berjalan secara internal (`127.0.0.1:8001`, diproteksi header `X-Internal-API-Key`, tidak terekspos ke publik) khusus untuk:
     - Deteksi wajah & 68 facial landmarks secara real-time.
     - Validasi kualitas gambar (ketajaman/Laplacian blur, pencahayaan/brightness, kontras, ukuran rasio wajah, posisi wajah).
     - Pemeriksaan anti-spoofing / liveness (Eye Aspect Ratio / EAR, analisis variasi gerakan antar frame multi-capture, analisis tekstur/glare).
     - Ekstraksi face embedding **128 dimensi `dlib_face_recognition_resnet_model_v1`** yang **100% kompatibel** dengan seluruh encoding lama pada `encodings/*.pkl`.
   - **Catatan Transparansi**: Sistem ini menggunakan arsitektur **Go sebagai backend utama + Vue.js 3 sebagai frontend utama + MySQL sebagai database + Python internal inference microservice** demi menjaga kompatibilitas penuh dengan embedding 128-d proyek lama.

---

## 4. Rencana Migrasi Bertahap

1. **Tahap 1 – Audit & Perencanaan** *(Selesai)*: Inventaris kode lama, analisis `.pkl` & `users.json`, dokumentasi arsitektur.
2. **Tahap 2 – Backend Golang & Database MySQL**:
   - Skema tabel: `roles`, `users`, `face_encodings`, `attendances`, `settings`, `activity_logs` dengan foreign key, index, dan unique constraint harian (`uniq_user_attendance_date`).
   - Clean architecture modular: `cmd/`, `config/`, `internal/{handler,service,repository,middleware,model,dto,routes}`, `migrations/`, `pkg/`.
   - Autentikasi JWT (access + refresh/logout revocation support), bcrypt + auto-upgrade legacy scrypt, RBAC (`admin`, `student`), rate limiter, validator, CORS, centralized error handler, database transactions.
3. **Tahap 3 – Integrasi Face Recognition Service**:
   - Layanan Python FastAPI `face-service/` dengan model `dlib_face_recognition_resnet_model_v1` + `shape_predictor_68_face_landmarks`.
   - Pengujian akurasi & kompatibilitas terhadap encoding `.pkl` lama.
   - Distance matching dilakukan langsung di Go menggunakan Euclidean Distance dengan `tolerance` dinamis dari tabel `settings` (default `0.45`).
4. **Tahap 4 – Frontend Modern Vue.js 3**:
   - Vue 3 Composition API, Vite, Vue Router, Pinia, Axios, Tailwind CSS, Lucide Icons, Chart.js.
   - Desain SaaS modern (Light & Dark mode, sidebar responsive, reusable components).
   - 10+ halaman terhubung penuh ke API backend: Login, Register, Admin Dashboard, User Dashboard, User Management, Face Registration, Attendance Camera, Attendance History, Attendance Reports, Profile, Settings.
5. **Tahap 5 – Integrasi & Migrasi Data Lama**:
   - Tool migrasi `backend/cmd/migrate-legacy` membaca `users/users.json`, `encodings/*.pkl` (parser pickle native di Go untuk array `<f8` 128-d tanpa perlu Python!), dan `attendance/attendance.csv` (bila ada) ke MySQL secara idempoten.
6. **Tahap 6 – Pengujian & Dokumentasi**:
   - Unit test (distance matching, password hashing/upgrade, attendance status/cooldown, legacy pickle parser).
   - Integration test API + MySQL + Face Service + Frontend build & verifikasi live.
   - `README.md`, `.env.example`, `docker-compose.yml`, dokumentasi endpoint API.
