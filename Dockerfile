FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx mariadb-server redis-server curl tar unzip ca-certificates composer \
    php8.3-cli php8.3-fpm php8.3-gd php8.3-mysql php8.3-mbstring php8.3-bcmath \
    php8.3-xml php8.3-curl php8.3-zip php8.3-redis \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/www/pterodactyl && cd /var/www/pterodactyl \
    && curl -L https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz | tar -xz \
    && chmod -R 755 storage/* bootstrap/cache \
    && cp .env.example .env \
    && COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader --no-interaction \
    && chown -R www-data:www-data /var/www/pterodactyl

RUN rm -f /etc/nginx/sites-enabled/default
COPY nginx.conf /etc/nginx/sites-enabled/pterodactyl.conf

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 10000
CMD ["/start.sh"]
