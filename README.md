<div align="center">

# 🎓 UniLife

**Aplikasi Mobile Terpadu untuk Manajemen Jadwal Kuliah, Materi Belajar, dan Kesehatan Mahasiswa**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![GetX](https://img.shields.io/badge/State_Management-GetX-8A2BE2)](https://pub.dev/packages/get)
[![NestJS](https://img.shields.io/badge/NestJS-12-E0234E?logo=nestjs&logoColor=white)](https://nestjs.com)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Prisma](https://img.shields.io/badge/Prisma-ORM_v6-2D3748?logo=prisma&logoColor=white)](https://www.prisma.io)
[![Swagger](https://img.shields.io/badge/API_Docs-Swagger-85EA2D?logo=swagger&logoColor=black)](http://localhost:3000/api/docs)

[Tentang Project](#-tentang-project) •
[Fitur Utama](#-fitur-utama) •
[Demo Aplikasi](#-demo-aplikasi) •
[Arsitektur & Tech Stack](#-arsitektur--tech-stack) •
[Dokumentasi API](#-dokumentasi-rest-api) •
[Instalasi](#-cara-menjalankan-project) •
[Tim Pengembang](#-anggota-kelompok)

</div>

---

## 📖 Tentang Project

**UniLife** adalah aplikasi mobile berbasis Flutter dengan backend REST API NestJS dan database PostgreSQL yang dirancang untuk membantu mahasiswa mengelola kehidupan perkuliahan secara seimbang dalam satu tempat.

Mahasiswa sering menghadapi tiga kendala utama: jadwal kuliah dan organisasi yang saling bertabrakan, materi belajar (catatan fisik maupun dokumen digital) yang tercecer, serta kesehatan fisik dan mental yang terabaikan saat tugas menumpuk. UniLife menjawab masalah tersebut melalui kombinasi kalender pintar dengan deteksi bentrok, pengelola materi berbasis folder & pemindai kamera, serta pemantau kesejahteraan harian (*wellness tracker*).

---

## ✨ Fitur Utama

### 📱 Aplikasi Mobile (Flutter + GetX)

* **🏠 Beranda (Dashboard Ringkas)**
  * Ringkasan real-time jumlah jadwal hari ini, total materi tersimpan, mood harian, dan status kesejahteraan.
  * Daftar agenda kuliah hari ini yang diurutkan otomatis serta tombol akses cepat ke setiap modul.
* **📅 Manajemen Jadwal Kegiatan (`Schedule`)**
  * Kalender interaktif 24 jam dengan 5 mode tampilan (*Day, Work Week, Week, Month, Schedule*) dan kontrol *pinch-to-zoom* skala waktu.
  * Dukungan jadwal berulang (*Daily, Weekly, Monthly*) dengan batas pertemuan fleksibel (4, 8, 14, 16 pertemuan, atau tanpa batas).
  * **Deteksi Jadwal Bentrok Otomatis:** memberi peringatan sebelum menyimpan jadwal yang bertabrakan dan menandai slot bentrok di kalender.
  * Filter dan manajemen **Tag Kategori Kustom** dengan pilihan warna sendiri.
* **📁 Pengelola Materi & Tugas (`Materials`)**
  * Pengelompokan materi per folder mata kuliah (tambah, lihat, dan hapus folder).
  * **Scan Materi via Kamera:** memotret catatan papan tulis atau dokumen fisik langsung dari aplikasi.
  * **Upload Multi-Format:** mendukung gambar, PDF, Word, Excel, PowerPoint, audio, dan video lengkap dengan pratinjau zoom gambar, buka dokumen native, ubah nama (*rename*), dan pindah folder.
* **💚 Kesehatan & Kesejahteraan (`Wellness`)**
  * **Indeks Kesejahteraan Harian (0–100%) & Analisis Risiko Burnout** beserta rekomendasi kesehatan adaptif.
  * Pelacak **Mood**, asupan **Air Putih** (target 8 gelas / 2000 ml), keteraturan **Pola Makan** (sarapan, siang, malam), serta **Durasi Tidur** & pengingat istirahat.
  * **Afirmasi & Motivasi Harian** terintegrasi REST API publik (dengan cadangan *offline* otomatis).
  * Rekap *Check-In* harian dan riwayat jurnal kesehatan.

### ⚙️ Backend Server (NestJS + PostgreSQL + Prisma)

* **Autentikasi JWT:** registrasi, login dengan hashing `bcrypt`, dan proteksi *endpoint* berbasis `Bearer Token`.
* **Validasi & Pola Arsitektur:** validasi input otomatis (`class-validator` + DTO) dan pemisahan query database menggunakan *Repository Pattern*.
* **Manajemen File:** unggah *multipart* (`Multer`) beserta akses file statis (`/uploads/...`).
* **Dokumentasi Interaktif:** Swagger OpenAPI tersedia otomatis di `/api/docs`.

### 🗺️ Status & Roadmap Pengembangan

- [x] UI & logika fitur Beranda, Jadwal, Materi, dan Wellness (Flutter + GetX)
- [x] REST API Backend & skema PostgreSQL (Auth, Schedules, Materials, Wellness)
- [ ] Integrasi penuh Flutter frontend ke REST API NestJS
- [ ] Implementasi penuh Google Maps interaktif untuk lokasi gedung kampus
- [ ] Penjadwalan notifikasi pengingat kuliah dan waktu tidur (*Local Notification*)

---

## 🎥 Demo Aplikasi

> Coming soom.

| Beranda | Kalender Jadwal | Materi & Scan | Kesehatan (Wellness) |
| :---: | :---: | :---: | :---: |
| ![Beranda](docs/screenshots/home.png) | ![Jadwal](docs/screenshots/schedule.png) | ![Materi](docs/screenshots/materials.png) | ![Wellness](docs/screenshots/wellness.png) |

🔗 **Video Demo:** *(Tambahkan link demo aplikasi di sini)*

---

## 🏗️ Arsitektur & Tech Stack

### Tech Stack

| Layer | Teknologi |
| :--- | :--- |
| **Mobile Frontend** | Flutter, Dart, GetX (State Management & Routing) |
| **UI & Utilitas Mobile** | Syncfusion Flutter Calendar, Camera, File Picker, Open Filex, Shared Preferences |
| **Backend Framework** | NestJS (TypeScript), Passport JWT, Bcrypt, Multer, Swagger |
| **Database & ORM** | PostgreSQL, Prisma ORM v6 |

### Struktur Direktori

```text
unilife_se4803/
├── lib/                                # Frontend Flutter (Feature-First)
│   ├── core/                           # Bindings, routes, theme, constants
│   └── features/
│       ├── auth/                       # Halaman & controller autentikasi
│       ├── home/                       # Dashboard & navigasi utama
│       ├── schedule/                   # Kalender, deteksi bentrok, tag kustom, peta
│       ├── materials/                  # Folder mata kuliah, upload file, kamera scan
│       └── wellness/                   # Skor burnout, pelacak fisik/mental, quotes API
│
└── backend/                            # Backend NestJS (Modular + Repository Pattern)
    ├── prisma/
    │   ├── schema.prisma               # 6 model: User, Schedule, CustomTag, MaterialFolder, Material, WellnessLog
    │   └── migrations/                 # Riwayat migrasi PostgreSQL
    └── src/
        ├── common/                     # JWT Auth Guard & CurrentUser Decorator
        ├── database/                   # PrismaModule & PrismaService
        └── modules/
            ├── auth/                   # dto/, repositories/, strategies/
            ├── schedules/              # dto/, repositories/ (schedules & custom tags)
            ├── materials/              # dto/, repositories/ (folders & file upload)
            └── wellness/               # dto/, repositories/ (daily logs & scoring)
```

---

## 📡 Dokumentasi REST API

Base URL lokal: `http://localhost:3000/api`  
Swagger UI: `http://localhost:3000/api/docs`

Seluruh endpoint selain `/auth/register` dan `/auth/login` membutuhkan header `Authorization: Bearer <accessToken>`.

| Modul | Method | Endpoint | Deskripsi |
| :--- | :---: | :--- | :--- |
| **Auth** | `POST` | `/auth/register` | Registrasi akun mahasiswa baru |
| | `POST` | `/auth/login` | Login dan mendapatkan JWT `accessToken` |
| | `GET` | `/auth/me` | Mengambil profil pengguna yang sedang login |
| **Schedules** | `GET` | `/schedules` | Daftar jadwal (opsional query `?category=...`) |
| | `POST` | `/schedules` | Tambah jadwal baru (mendukung `recurrenceRule`) |
| | `PATCH` | `/schedules/:id` | Ubah data jadwal |
| | `DELETE` | `/schedules/:id` | Hapus jadwal |
| | `GET` / `POST` | `/schedules/tags` | Daftar atau tambah tag kategori kustom |
| | `DELETE` | `/schedules/tags/:id` | Hapus tag kategori kustom |
| **Materials** | `GET` / `POST` | `/materials/folders` | Daftar atau buat folder mata kuliah |
| | `DELETE` | `/materials/folders/:id` | Hapus folder beserta file di dalamnya |
| | `GET` | `/materials` | Daftar file (`?folderId=unorganized` untuk file di luar folder) |
| | `POST` | `/materials/upload` | Unggah file (`multipart/form-data`, key `file` & opsional `folderId`) |
| | `PATCH` / `DELETE` | `/materials/:id` | Ubah nama / pindah folder atau hapus file |
| **Wellness** | `GET` | `/wellness/logs` | Riwayat check-in kesehatan harian (`?limit=30`) |
| | `PUT` | `/wellness/logs` | Simpan atau perbarui check-in harian (`YYYY-MM-DD`) |
| | `GET` / `DELETE` | `/wellness/logs/:date` | Ambil atau hapus log pada tanggal tertentu |

---

## 🚀 Cara Menjalankan Project

### Prasyarat

* **Flutter SDK** (`>= 3.x`, Dart SDK `^3.13.5`)
* **Node.js** (`>= 20.x`) & **npm**
* **PostgreSQL** (`>= 15`)

### 1. Clone Repository

```bash
git clone [https://github.com/tntdoom456/unilife_se4803.git](https://github.com/tntdoom456/unilife_se4803.git)
cd unilife_se4803
```

### 2. Menjalankan Backend (NestJS + PostgreSQL)

```bash
cd backend
npm install
```

Buat file `backend/.env` (salin dari `backend/.env.example`) dan sesuaikan koneksi PostgreSQL lokal kamu:

```env
PORT=3000
DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/unilife_db?schema=public"
JWT_SECRET="ganti_dengan_secret_key_rahasia"
JWT_EXPIRES_IN="7d"
```

Pastikan database `unilife_db` sudah dibuat di PostgreSQL, lalu jalankan migrasi dan server:

```bash
npx prisma migrate dev
npm run start:dev
```

Server berjalan di `http://localhost:3000/api` dan dokumentasi Swagger di `http://localhost:3000/api/docs`.

### 3. Menjalankan Frontend (Flutter)

Buka terminal baru di root folder project:

```bash
flutter pub get
flutter run
```

---

## 👥 Anggota Kelompok

**Mata Kuliah:** Pemrograman Perangkat Bergerak (PPB) — Kelas **SE-48-03**  
**Program Studi:** S1 Rekayasa Perangkat Lunak / Informatika, Telkom University

| No | Nama Lengkap | NIM | Peran / Kontribusi | GitHub |
| :-: | :--- | :--- | :--- | :--- |
| 1 | Arkananta Odysa | `1302XXXXXX` | Full-Stack / Backend & Mobile | [@ArkanantaOdysa](https://github.com/ArkanantaOdysa) |
| 2 | *(Nama Anggota 2)* | `1302XXXXXX` | *(Peran)* | [@username](https://github.com) |

---

## 📄 Lisensi

Project ini dikembangkan untuk keperluan akademik pada mata kuliah Pemrograman Perangkat Bergerak di Telkom University.