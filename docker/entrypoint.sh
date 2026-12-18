#!/bin/sh
# Dijalankan setiap container start (setiap deploy di Dokploy).
set -e

cd /var/www/html

# Folder upload dipasang sebagai volume, jadi pastikan ada dan bisa ditulis
mkdir -p storage/app/public/reports storage/framework/cache storage/framework/sessions storage/framework/views storage/logs
chown -R www-data:www-data storage bootstrap/cache

# public/storage -> storage/app/public (supaya foto laporan bisa dibuka)
php artisan storage:link --force >/dev/null 2>&1 || true

# Tunggu MySQL siap, lalu jalankan migration
echo "Menunggu database..."
i=0
until php artisan migrate --force; do
    i=$((i + 1))
    if [ "$i" -ge 15 ]; then
        echo "Database tidak bisa dihubungi, berhenti."
        exit 1
    fi
    sleep 3
done

# Isi data contoh hanya kalau SEED_ON_DEPLOY=true DAN tabel users masih kosong
if [ "$SEED_ON_DEPLOY" = "true" ]; then
    user_count=$(php artisan tinker --execute="echo App\Models\User::count();" 2>/dev/null | tail -n 1)
    if [ "$user_count" = "0" ]; then
        echo "Database kosong, menjalankan seeder..."
        php artisan db:seed --force
    else
        echo "Data sudah ada, seeder dilewati."
    fi
fi

# Cache config, route, dan view supaya lebih cepat
php artisan config:cache
php artisan route:cache
php artisan view:cache

exec "$@"
