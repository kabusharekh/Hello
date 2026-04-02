#!/bin/bash
# Deploy Nextcloud configuration to kserver@192.168.0.60
# Usage: ./deploy.sh [php_version]
#   php_version: e.g. 8.1 (default), 8.2, 8.3

set -euo pipefail

REMOTE_USER="kserver"
REMOTE_HOST="192.168.0.60"
PHP_VERSION="${1:-8.1}"

NGINX_SRC="nginx/nextcloud.conf"
NGINX_DEST="/etc/nginx/sites-available/nextcloud"
NGINX_LINK="/etc/nginx/sites-enabled/nextcloud"

PHP_SRC="php/php-fpm-nextcloud.ini"
PHP_DEST="/etc/php/${PHP_VERSION}/fpm/conf.d/99-nextcloud.ini"

echo "==> Deploying to ${REMOTE_USER}@${REMOTE_HOST} (PHP ${PHP_VERSION})"

# Copy nginx config
echo "--> Copying nginx config..."
scp "${NGINX_SRC}" "${REMOTE_USER}@${REMOTE_HOST}:/tmp/nextcloud.conf"
ssh "${REMOTE_USER}@${REMOTE_HOST}" bash -s <<EOF
  sudo cp /tmp/nextcloud.conf ${NGINX_DEST}
  sudo ln -sf ${NGINX_DEST} ${NGINX_LINK}
  sudo nginx -t
  sudo systemctl reload nginx
  echo "nginx reloaded"
EOF

# Copy PHP-FPM config
echo "--> Copying PHP-FPM config (PHP ${PHP_VERSION})..."
scp "${PHP_SRC}" "${REMOTE_USER}@${REMOTE_HOST}:/tmp/99-nextcloud.ini"
ssh "${REMOTE_USER}@${REMOTE_HOST}" bash -s <<EOF
  sudo cp /tmp/99-nextcloud.ini ${PHP_DEST}
  sudo systemctl restart php${PHP_VERSION}-fpm
  echo "php${PHP_VERSION}-fpm restarted"
EOF

echo "==> Done. Nextcloud configs deployed successfully."
