#!/usr/bin/env bash
set -euo pipefail

# Adds a second, temporary Cloudflare Quick Tunnel for the Control Service.
# It does not change the Notebook API tunnel on port 8095.
SERVICE_NAME="whisperwood-online-demo-tunnel"
ORIGIN_URL="${CONTROL_ORIGIN_URL:-http://127.0.0.1:7000}"
RUN_USER="${CONTROL_TUNNEL_USER:-whisperwooddemo}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo CONTROL_ORIGIN_URL=http://127.0.0.1:7000 bash $0" >&2
  exit 1
fi

command -v cloudflared >/dev/null 2>&1 || {
  echo "cloudflared is not installed. Install it before running this script." >&2
  exit 1
}

id "${RUN_USER}" >/dev/null 2>&1 || {
  echo "Tunnel user does not exist: ${RUN_USER}" >&2
  exit 1
}

cat > "/etc/systemd/system/${SERVICE_NAME}.service" <<EOF
[Unit]
Description=Whisperwood Online Demo Control Cloudflare Tunnel (separate from Notebook API)
After=network-online.target whisperwood-control.service
Wants=network-online.target
Requires=whisperwood-control.service

[Service]
Type=simple
User=${RUN_USER}
ExecStart=/usr/bin/cloudflared tunnel --no-autoupdate --url ${ORIGIN_URL} --loglevel info
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now "${SERVICE_NAME}.service"
systemctl --no-pager --full status "${SERVICE_NAME}.service" || true
echo
echo "The temporary URL is in: journalctl -u ${SERVICE_NAME}.service"
echo "This tunnel forwards only to ${ORIGIN_URL}; the Notebook API tunnel is unchanged."
