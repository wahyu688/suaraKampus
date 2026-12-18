# Deploy SuaraKampus ke VPS (Dokploy)

Aplikasi dibangun dari `Dockerfile` (PHP 8.3 + Apache). Database MySQL dibuat
sebagai service terpisah di Dokploy. Setiap container start, `docker/entrypoint.sh`
otomatis menjalankan `storage:link`, `migrate --force`, dan cache config/route/view.

## 1. Buat project dan database

1. Buka panel Dokploy (`http://IP-VPS:3000`) → **Create Project**, misalnya `suarakampus`.
2. Di dalam project: **Create Service → Database → MySQL**.
   - Database Name: `suarakampus`
   - User: `suarakampus`, isi password, lalu **Deploy**.
3. Buka tab database itu, catat **Internal Host** (contoh `suarakampus-mysql-abc123`).
   Host ini hanya bisa diakses dari container lain di VPS yang sama, dan itu sudah cukup.

## 2. Buat aplikasi

1. **Create Service → Application**, nama `web`.
2. Tab **General → Provider**: pilih GitHub (atau Git URL repo), branch `dev`.
3. **Build Type: Dockerfile**, Docker File: `Dockerfile`, Context: `.`. Simpan.

## 3. Environment variables

Tab **Environment**, isi (ganti nilai yang dalam `< >`):

```env
APP_NAME=SuaraKampus
APP_ENV=production
APP_DEBUG=false
APP_KEY=<hasil php artisan key:generate --show>
APP_URL=https://<domain-kamu>
APP_LOCALE=id
APP_FALLBACK_LOCALE=en

LOG_CHANNEL=stderr
LOG_LEVEL=warning

DB_CONNECTION=mysql
DB_HOST=<internal host MySQL dari langkah 1>
DB_PORT=3306
DB_DATABASE=suarakampus
DB_USERNAME=suarakampus
DB_PASSWORD=<password MySQL>

SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=local

# true = isi data demo otomatis kalau tabel users masih kosong (aman di-deploy ulang)
SEED_ON_DEPLOY=true
```

`APP_KEY` bisa disalin dari Railway kemarin, atau dibuat di laptop:
`php artisan key:generate --show`.

## 4. Volume untuk foto laporan

Tanpa volume, foto upload hilang setiap redeploy.

Tab **Advanced → Volumes/Mounts → Add Volume**:
- Type: **Volume**, Volume Name: `suarakampus-uploads`
- Mount Path: `/var/www/html/storage/app/public`

## 5. Domain

Tab **Domains → Add Domain**:
- Host: domain/subdomain kamu (A record harus mengarah ke IP VPS), **atau** klik
  ikon dadu untuk domain gratis `*.traefik.me` kalau belum punya domain.
- Container Port: **80**
- HTTPS: aktif, Certificate: **Let's Encrypt** (tidak perlu untuk `traefik.me`).

Pastikan `APP_URL` di Environment sama dengan domain ini (pakai `https://`).

## 6. Deploy

Klik **Deploy**, lalu pantau tab **Logs**. Log yang normal:

```
Menunggu database...
INFO  Running migrations.
Database kosong, menjalankan seeder...
```

Buka domainnya, login pakai akun demo (`mahasiswa@binus.ac.id` / `password`, dst).

## Perintah berguna (tab Terminal di aplikasi)

```bash
php artisan migrate:fresh --seed --force   # reset database ke data contoh
php artisan db:seed --class=DemoPaginationSeeder --force
php artisan about                          # cek konfigurasi
```

Setelah mengubah Environment, klik **Redeploy** supaya config cache dibuat ulang.

## Kalau ada masalah

| Gejala | Penyebab | Solusi |
|---|---|---|
| Log berhenti di "Database tidak bisa dihubungi" | `DB_HOST`/password salah, atau MySQL belum jalan | Cek Internal Host & status service MySQL |
| CSS/gambar pakai `http://` atau tidak muncul | `APP_URL` tidak cocok dengan domain | Samakan `APP_URL`, lalu Redeploy |
| Error 500 tanpa detail | `APP_KEY` kosong | Isi `APP_KEY`, Redeploy |
| Foto laporan 404 | Volume belum dipasang / redeploy sebelum ada volume | Pasang volume langkah 4 |
| Upload gagal "too large" | Foto > 5 MB | Memang ditolak validasi |
