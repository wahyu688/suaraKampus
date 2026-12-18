<h1 align="center">📢 SuaraKampus</h1>

<p align="center">
  Saluran pengaduan untuk mahasiswa dan dosen BINUS: lapor masalah di kampus, pantau sampai selesai.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Laravel-12-FF2D20?logo=laravel&logoColor=white" alt="Laravel 12">
  <img src="https://img.shields.io/badge/PHP-8.3-777BB4?logo=php&logoColor=white" alt="PHP 8.3">
  <img src="https://img.shields.io/badge/MySQL-8-4479A1?logo=mysql&logoColor=white" alt="MySQL">
  <img src="https://img.shields.io/badge/Bootstrap-5-7952B3?logo=bootstrap&logoColor=white" alt="Bootstrap 5">
  <img src="https://img.shields.io/badge/Docker-Dokploy-2496ED?logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/SDG-16-00689D" alt="SDG 16">
</p>

<p align="center">
  <a href="http://suarakampus-suarakampus-xcdpay-b934a3-187-127-223-28.sslip.io"><b>🌐 Lihat demo</b></a>
  ·
  <a href="#-akun-demo">Akun demo</a>
  ·
  <a href="#-menjalankan-di-lokal">Jalankan di lokal</a>
  ·
  <a href="docs/DEPLOY-DOKPLOY.md">Panduan deploy</a>
</p>

---

## Tentang

Masalah kecil di kampus sering dibiarkan karena mahasiswa tidak tahu harus lapor ke mana: AC kelas mati, tempat sampah penuh, lampu koridor padam. Masalah pribadi seperti perundungan atau konflik kelompok lebih sulit lagi diceritakan.

**SuaraKampus** menyediakan satu tempat untuk melaporkan semuanya. Pelapor menulis deskripsi, melampirkan foto, dan bisa memilih untuk tetap **anonim**. Laporan diteruskan ke petugas yang tepat, lalu statusnya bisa dipantau dari *Menunggu* sampai *Selesai*.

Proyek ini mendukung **SDG 16: Peace, Justice and Strong Institutions** dengan saluran pengaduan yang mudah, aman, dan transparan.

## Fitur

**Untuk pelapor (mahasiswa & dosen)**
- Buat laporan dengan kategori, kampus, lokasi, tanggal kejadian, dan sampai 3 foto
- Mode anonim, otomatis disarankan untuk kategori sensitif
- Nomor laporan otomatis (`BN-2481`) dan riwayat status dalam bentuk timeline
- Kirim pesan ke petugas, batalkan laporan yang masih menunggu, beri penilaian setelah selesai
- Notifikasi lonceng setiap ada balasan atau perubahan status

**Untuk petugas, konselor, dan admin**
- Daftar laporan dengan filter status, ubah status disertai catatan, balas pelapor
- Kategori sensitif (perundungan, konflik, curhat akademik) **hanya** bisa dibuka konselor dan admin
- Identitas pelapor anonim disembunyikan dari petugas
- Admin mengelola kategori dan akun petugas (password sementara wajib diganti saat login pertama)

**Tampilan**
- Responsif: navbar di desktop, tab bar bawah di mobile
- Gaya visual mengikuti BINUS Maya

## Peran pengguna

| Role | Akses |
|---|---|
| `student` | Daftar sendiri dengan email `@binus.ac.id` + NIM. Membuat dan memantau laporan sendiri |
| `employee` | Dosen/staf, daftar sendiri dengan email `@binus.edu`. Hak sama seperti mahasiswa |
| `staff` | Menangani laporan kategori **non-sensitif** |
| `counselor` | Menangani laporan kategori **sensitif** |
| `admin` | Melihat semua laporan, mengelola kategori dan petugas |

Akun `staff`, `counselor`, dan `admin` hanya bisa dibuat oleh admin.

## Akun demo

Semua akun memakai password **`password`**.

| Email | Role |
|---|---|
| `mahasiswa@binus.ac.id` | Mahasiswa (punya 5 laporan contoh) |
| `dosen@binus.edu` | Dosen |
| `petugas@binus.edu` | Petugas Building Management |
| `keamanan@binus.edu` | Petugas Keamanan Kampus |
| `konselor@binus.edu` | Konselor |
| `admin@binus.edu` | Admin |

## Tech stack

- **Laravel 12** dengan PHP 8.3, tanpa starter kit. Autentikasi ditulis manual
- **MySQL / MariaDB** dengan Eloquent ORM
- **Blade + Bootstrap 5** (CDN), ditambah design token di `public/css/suarakampus.css`
- **Vanilla JavaScript** seperlunya (pratinjau foto, saran mode anonim)
- **Docker + Dokploy** untuk deploy ke VPS

## Menjalankan di lokal

Butuh PHP 8.3+, Composer, dan MySQL (misalnya lewat XAMPP atau Laragon).

```bash
git clone https://github.com/wahyu688/suaraKampus.git
cd suaraKampus

composer install
cp .env.example .env          # Windows: copy .env.example .env
php artisan key:generate
```

Buat database kosong bernama `suarakampus`, sesuaikan `DB_USERNAME` dan `DB_PASSWORD` di `.env`, lalu:

```bash
php artisan migrate --seed
php artisan storage:link
php artisan serve
```

Buka <http://localhost:8000>.

**Perintah berguna**

```bash
php artisan migrate:fresh --seed                   # reset database ke data contoh
php artisan db:seed --class=DemoPaginationSeeder   # tambah 25 laporan untuk uji pagination
```

## Deploy

Repo ini sudah menyertakan `Dockerfile` (PHP 8.3 + Apache). Saat container start, migration dan cache dijalankan otomatis, dan data contoh diisi kalau database masih kosong.

Langkah lengkap di Dokploy ada di **[docs/DEPLOY-DOKPLOY.md](docs/DEPLOY-DOKPLOY.md)**.

## Struktur proyek

```
app/
├── Http/Controllers/
│   ├── Auth/        login, daftar, ganti password
│   ├── Staff/       halaman petugas & konselor
│   └── Admin/       kelola kategori & petugas
├── Http/Middleware/ cek role & paksa ganti password
├── Http/Requests/   validasi form (Form Request)
├── Models/          User, Report, Category, Campus, ...
└── Notifications/   notifikasi lonceng
database/
├── migrations/
├── factories/
└── seeders/         data kampus, kategori, akun & laporan demo
resources/views/     Blade: layout, komponen, halaman
docker/              entrypoint & konfigurasi PHP untuk container
```

## Konsep Laravel yang dipakai

Proyek ini adalah tugas kelompok mata kuliah, jadi setiap fitur sengaja memakai materi kelas:

- **Routing:** route bernama, group, prefix, middleware, route model binding (`{report:code}`)
- **Controller:** controller biasa dan gaya resource (`index`, `create`, `store`, `show`, `update`)
- **Blade:** layout, komponen (`<x-status-badge>`, `<x-report-card>`, `<x-flash>`), `@error`, `old()`
- **Database:** migration, seeder, factory
- **Eloquent:** relasi `belongsTo`/`hasMany`, eager loading, scope, accessor, casts, model event
- **Validasi:** Form Request dengan pesan error bahasa Indonesia
- **Autentikasi manual:** `Auth::attempt()`, hashing password, regenerasi session
- **Otorisasi:** middleware role dan pengecekan kepemilikan laporan
- **Upload file:** `Storage` disk `public`
- **Lainnya:** flash message, pagination, database notification

---

<p align="center">Proyek kelompok mata kuliah · BINUS University</p>
