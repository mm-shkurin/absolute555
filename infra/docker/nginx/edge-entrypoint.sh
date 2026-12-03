#!/bin/sh
# Pick HTTP-only or TLS config depending on whether certs for DOMAIN exist.
set -eu

DOMAIN="${DOMAIN:?DOMAIN must be set}"
TEMPLATE_DIR=/etc/nginx/edge-templates
OUT=/etc/nginx/conf.d/default.conf

# Drop the stock default so only our rendered server blocks apply.
rm -f /etc/nginx/conf.d/default.conf

if [ -f "/etc/letsencrypt/live/${DOMAIN}/fullchain.pem" ]; then
  echo "edge: TLS certs found for ${DOMAIN}, using SSL config"
  envsubst '${DOMAIN}' < "${TEMPLATE_DIR}/edge-ssl.conf.template" > "$OUT"
else
  echo "edge: no TLS certs for ${DOMAIN}, using HTTP-only config"
  envsubst '${DOMAIN}' < "${TEMPLATE_DIR}/edge.conf.template" > "$OUT"
fi

exec nginx -g 'daemon off;'
