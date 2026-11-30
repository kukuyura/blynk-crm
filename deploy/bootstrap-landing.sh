#!/usr/bin/env bash
# Idempotent first-time setup for blynk-crm.ru landing on a shared VM.
# Safe defaults: own directory, own nginx site file, never touches default_server.
set -euo pipefail

WEB_ROOT="${BLYNK_WEB_ROOT:-/var/www/blynk-crm}"
SITE_AVAILABLE="/etc/nginx/sites-available/blynk-crm.ru"
SITE_ENABLED="/etc/nginx/sites-enabled/blynk-crm.ru"
CONF_SRC="$(cd "$(dirname "$0")" && pwd)/nginx-blynk-crm.ru.conf"

echo "==> BLYNK bootstrap"
echo "    web root: $WEB_ROOT"

if ! command -v nginx >/dev/null 2>&1; then
  echo "nginx not found. Install with: sudo apt-get update && sudo apt-get install -y nginx"
  echo "Aborting without changes to other stacks."
  exit 2
fi

sudo mkdir -p "$WEB_ROOT"
sudo chown -R "$USER:$USER" "$WEB_ROOT" || sudo chown -R www-data:www-data "$WEB_ROOT"

if [[ -f "$CONF_SRC" ]]; then
  sudo cp "$CONF_SRC" "$SITE_AVAILABLE"
else
  echo "Missing $CONF_SRC" >&2
  exit 1
fi

if [[ ! -e "$SITE_ENABLED" ]]; then
  sudo ln -s "$SITE_AVAILABLE" "$SITE_ENABLED"
fi

sudo nginx -t
sudo systemctl reload nginx
echo "==> nginx site blynk-crm.ru enabled (HTTP). Run certbot after DNS propagates:"
echo "    sudo certbot --nginx -d blynk-crm.ru -d www.blynk-crm.ru"
