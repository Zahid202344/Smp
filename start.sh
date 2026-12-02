#!/bin/bash
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-ChangeMe12345}"
DB_PASS="$(head -c 12 /dev/urandom | base64 | tr -dc 'A-Za-z0-9')pw1"
APP_URL="${RENDER_EXTERNAL_URL:-http://localhost:10000}"

mkdir -p /run/mysqld /run/php
chown mysql:mysql /run/mysqld

mysqld_safe --skip-name-resolve --innodb-buffer-pool-size=24M \
  --performance-schema=OFF --max-connections=20 >/dev/null 2>&1 &
until mysqladmin ping --silent 2>/dev/null; do sleep 1; done

mysql -e "CREATE DATABASE IF NOT EXISTS panel;
CREATE USER IF NOT EXISTS 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
ALTER USER 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON panel.* TO 'pterodactyl'@'127.0.0.1'; FLUSH PRIVILEGES;"

redis-server --daemonize yes --maxmemory 24mb --save "" >/dev/null

cd /var/www/pterodactyl
php artisan key:generate --force
php artisan p:environment:setup --author="$ADMIN_EMAIL" --url="$APP_URL" \
  --timezone=Asia/Dhaka --cache=redis --session=redis --queue=redis \
  --redis-host=127.0.0.1 --redis-pass= --redis-port=6379 \
  --settings-ui=true --telemetry=false --no-interaction
php artisan p:environment:database --host=127.0.0.1 --port=3306 \
  --database=panel --username=pterodactyl --password="$DB_PASS" --no-interaction
echo "TRUSTED_PROXIES=*" >> .env
php artisan migrate --seed --force
php artisan p:user:make --email="$ADMIN_EMAIL" --username=admin \
  --name-first=Admin --name-last=User --password="$ADMIN_PASSWORD" --admin=1 --no-interaction
chown -R www-data:www-data /var/www/pterodactyl

su -s /bin/bash www-data -c "php artisan queue:work --queue=high,standard,low --tries=3" &
(while true; do su -s /bin/bash www-data -c "php artisan schedule:run" >/dev/null 2>&1; sleep 60; done) &
(while true; do sleep 600; curl -s -o /dev/null "$APP_URL"; done) &

sed -i 's/^pm.max_children.*/pm.max_children = 3/' /etc/php/8.3/fpm/pool.d/www.conf
php-fpm8.3 -D
exec nginx -g 'daemon off;'
