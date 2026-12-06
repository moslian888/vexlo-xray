#!/bin/sh
# Entrypoint: build Xray config + Caddyfile from env vars, then run both.
# Required env vars (set in the Vexlo console, encrypted):
#   UUID     - VLESS client UUID (must be secret, never commit it)
#   WS_PATH  - WebSocket path, e.g. /vl-xxxxxxxxxxxxxxxx
# Optional:
#   PORT     - port the platform routes to (Vexlo injects it); default 8080
set -eu

PORT="${PORT:-8080}"
UUID="${UUID:?environment variable UUID is required}"
WS_PATH="${WS_PATH:?environment variable WS_PATH is required}"

mkdir -p /etc/xray /etc/caddy

cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": 10000,
      "listen": "127.0.0.1",
      "protocol": "vless",
      "settings": {
        "clients": [ { "id": "$UUID" } ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "$WS_PATH" }
      }
    }
  ],
  "outbounds": [
    { "protocol": "freedom", "tag": "direct" },
    { "protocol": "blackhole", "tag": "blocked" }
  ]
}
EOF

sed -e "s|__PORT__|${PORT}|g" -e "s|__WS_PATH__|${WS_PATH}|g" \
  /Caddyfile.template > /etc/caddy/Caddyfile

/usr/local/bin/xray -config /etc/xray/config.json &
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
