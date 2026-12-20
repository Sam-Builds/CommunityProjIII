#!/usr/bin/env bash
# Run once on the server, with sudo:  sudo ./deploy/bootstrap.sh <runner-user>
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo."; exit 1; fi
RUNNER_USER="${1:?usage: sudo ./deploy/bootstrap.sh <runner-user>}"
LAN_CIDR="${LAN_CIDR:-192.168.0.0/16}"   # your LAN range, used to allow SSH
cd "$(dirname "$0")/docker"
set -a; . ./.env; set +a

command -v docker >/dev/null || curl -fsSL https://get.docker.com | sh
systemctl enable --now docker
usermod -aG docker "$RUNNER_USER"

install -d -o root -g docker -m 0750 /etc/shoppos
if [ ! -f /etc/shoppos/api.env ]; then
  KEY="$(openssl rand -base64 48 | tr -d '\n')"
  cat > /etc/shoppos/api.env <<ENV
ASPNETCORE_ENVIRONMENT=Production
ASPNETCORE_URLS=http://+:5071
Jwt__Key=$KEY
ShopPos__DatabasePath=/data/shoppos.db
Cors__AllowedOrigins__0=http://${SERVER_HOST}:${WEB_PORT}
ENV
  echo "Created /etc/shoppos/api.env"
fi
chown root:docker /etc/shoppos/api.env && chmod 0640 /etc/shoppos/api.env

ufw default deny incoming
ufw default allow outgoing
ufw allow from "$LAN_CIDR" to any port 22 proto tcp
ufw allow "${API_PORT}"/tcp
ufw allow "${WEB_PORT}"/tcp
ufw allow "${SITE_PORT}"/tcp
ufw --force enable
ufw status verbose
echo "Done. Restart the runner so it gets the docker group:  cd ~/actions-runner-shoppos && sudo ./svc.sh restart"
