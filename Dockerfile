# =========================
# 0) Base PHP
# =========================
FROM php:8.3-fpm-alpine AS php-base

# Composer inside container (allow root)
ENV COMPOSER_ALLOW_SUPERUSER=1

# Common base packages (shared by all stages)
RUN apk add --no-cache \
  bash curl git unzip tzdata \
  nginx supervisor

WORKDIR /var/www/html

# Composer binary
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer


# =========================
# 1) Build stage: PHP extensions + composer install (no scripts)
# =========================
FROM php-base AS php-build

# Build deps + headers for PHP extensions
RUN apk add --no-cache \
  $PHPIZE_DEPS \
  icu-dev libzip-dev zlib-dev \
  oniguruma-dev libxml2-dev \
  libpng-dev freetype-dev libjpeg-turbo-dev libwebp-dev

# Configure & build extensions
RUN docker-php-ext-configure intl \
  && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
  && docker-php-ext-install -j"$(nproc)" intl pdo pdo_mysql mbstring exif pcntl bcmath zip gd opcache

# Only composer files for better cache hit
COPY composer.json composer.lock ./

# Install vendor WITHOUT running composer scripts (no artisan at this stage)
RUN composer install \
  --no-dev --prefer-dist --no-interaction --no-progress --no-scripts


# =========================
# 2) Assets stage: Node build (Wayfinder disabled)
# =========================
FROM php-base AS assets

# Node + runtime libs used by some tooling (safe, small)
RUN apk add --no-cache nodejs npm \
  icu-libs libzip zlib oniguruma libxml2 \
  libpng freetype libjpeg-turbo libwebp

WORKDIR /var/www/html

# App source
COPY . /var/www/html

# Disable Wayfinder from running artisan during Vite build
# (vite.config must honor WAYFINDER_DISABLE=1 and no-op its 'command')
ENV APP_ENV=production
ENV APP_DEBUG=false
ENV WAYFINDER_DISABLE=1

# Build frontend assets
RUN npm ci --no-audit --fund=false \
  && npm run build \
  && rm -rf node_modules ~/.npm


# =========================
# 3) Runtime image
# =========================
FROM php-base AS runtime

# Runtime libs matching built extensions (no headers)
RUN apk add --no-cache \
  icu-libs libzip zlib oniguruma libxml2 \
  libpng freetype libjpeg-turbo libwebp

WORKDIR /var/www/html

# ---- system configs (adjust paths to your repo layout) ----
COPY docker/php.ini /usr/local/etc/php/php.ini
COPY docker/opcache.ini /usr/local/etc/php/conf.d/opcache.ini
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/supervisord.conf /etc/supervisord.conf

# ---- PHP extensions & INIs from build stage ----
COPY --from=php-build /usr/local/lib/php/extensions /usr/local/lib/php/extensions
COPY --from=php-build /usr/local/etc/php/conf.d /usr/local/etc/php/conf.d

# ---- Application code & built assets ----
COPY --from=assets /var/www/html /var/www/html

# ---- Composer vendor from build stage (not baked into assets) ----
COPY --from=php-build /var/www/html/vendor /var/www/html/vendor

# ---- Permissions & optional Laravel optimizations (non-fatal if env not ready) ----
RUN mkdir -p storage/logs storage/framework/{cache,sessions,views,testing} \
  && chown -R www-data:www-data storage bootstrap/cache \
  && chmod -R ug+rwX storage bootstrap/cache \
  && ln -sf /usr/share/zoneinfo/UTC /etc/localtime \
  && php artisan package:discover --ansi || true \
  && php artisan optimize:clear || true

# HTTP port
EXPOSE 80

# Healthcheck (ensure '/' or '/health' is served by nginx/app)
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s \
  CMD curl -fsS http://127.0.0.1/ || exit 1

# Entrypoint via supervisor to run php-fpm + nginx
CMD ["/usr/bin/supervisord","-c","/etc/supervisord.conf"]
