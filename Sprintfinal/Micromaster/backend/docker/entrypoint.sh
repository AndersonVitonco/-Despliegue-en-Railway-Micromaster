#!/bin/sh
set -e

cd /app

echo "[entrypoint] Preparing writable directories..."
mkdir -p \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    storage/app/public/photos \
    bootstrap/cache
chmod -R ug+rwX storage bootstrap/cache || true

php artisan config:clear >/dev/null 2>&1 || true
php artisan storage:link >/dev/null 2>&1 || true

echo "[entrypoint] Applying database migrations..."
attempt=0
until php artisan migrate --force; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 30 ]; then
        echo "[entrypoint] ERROR: database not reachable after ${attempt} attempts."
        exit 1
    fi
    echo "[entrypoint] Database not ready (attempt ${attempt}/30), retrying in 2s..."
    sleep 2
done

echo "[entrypoint] Seeding database (only when empty)..."
php docker/seed-if-empty.php

echo "[entrypoint] Starting HTTP server on port ${PORT:-8080}..."
export PHP_CLI_SERVER_WORKERS="${PHP_CLI_SERVER_WORKERS:-4}"
exec php artisan serve --host=0.0.0.0 --port="${PORT:-8080}"
