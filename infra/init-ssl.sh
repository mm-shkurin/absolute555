#!/usr/bin/env bash
# Issue (or renew) a Let's Encrypt cert for DOMAIN from infra/.env, then reload edge.
# Requires DNS A/AAAA for DOMAIN to already point at this host.
#
#   cd /srv/absolute555/infra && ./init-ssl.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

if [[ ! -f .env ]]; then
  echo "Нет infra/.env" >&2
  exit 1
fi

# shellcheck disable=SC1091
set -a
source .env
set +a

DOMAIN="${DOMAIN:?DOMAIN must be set in .env}"
EMAIL="${CERTBOT_EMAIL:?CERTBOT_EMAIL must be set in .env}"

COMPOSE=(docker compose -f docker-compose.yml -f docker-compose.edge.yml)

echo "== Issuing certificate for ${DOMAIN} =="
"${COMPOSE[@]}" run --rm --entrypoint certbot certbot certonly \
  --webroot -w /var/www/certbot \
  --email "$EMAIL" \
  --agree-tos \
  --no-eff-email \
  -d "$DOMAIN"

echo "== Reloading edge nginx with TLS config =="
"${COMPOSE[@]}" up -d --force-recreate edge

echo "Готово. Проверьте https://${DOMAIN}/health"
echo "После этого в .env: COOKIE_SECURE=true и URL на https://, затем recreate backend."
