# Vexlo Xray (VLESS + WebSocket) — private single-user node
# Base: Alpine + official Xray-core binary + Caddy as front door.
# Caddy terminates the platform edge traffic on $PORT:
#   - WS path  -> reverse-proxy to Xray on 127.0.0.1:10000
#   - anything else (health checks, probes) -> HTTP 200 "ok"
# Xray itself does NOT do TLS; TLS is terminated by Vexlo's edge (*.vexlo.cloud auto SSL).
# Secrets (UUID, WS_PATH) are NOT in this repo: set them as encrypted
# environment variables in the Vexlo console (see README.md).

FROM alpine:3.21

RUN apk add --no-cache ca-certificates curl unzip caddy

ARG XRAY_VERSION=26.11.9
RUN curl -fsSL --retry 3 -o /tmp/xray.zip \
      "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-64.zip" \
    && unzip -o /tmp/xray.zip -d /usr/local/bin/ \
    && rm -f /tmp/xray.zip \
    && chmod +x /usr/local/bin/xray \
    && /usr/local/bin/xray version

COPY entrypoint.sh /entrypoint.sh
COPY Caddyfile.template /Caddyfile.template
RUN chmod +x /entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
