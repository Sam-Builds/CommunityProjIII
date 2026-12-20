#!/usr/bin/env bash
# One-time server setup. Run from the repo:
#   cd ~/projects/CommunityProjIII/deploy/docker
#   sudo ./server-setup.sh "$(whoami)"
# Opens NO ports to the internet. SSH is allowed from your LAN only.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo."; exit 1; fi
RUNNER_USER="${1:?usage: sudo ./server-setup.sh <runner-user>}"
LAN_CIDR="${LAN_CIDR:-192.168.0.0/16}"   # change if your LAN uses another range, e.g. 10.0.0.0/8
DOCKER_DIR="$(cd "$(dirname "$0")" && pwd)"
id "$RUNNER_USER" >/dev/null 2>&1 || { echo "User '$RUNNER_USER' does not exist."; exit 1; }

echo "==> Docker (engine + compose plugin)"
if ! command -v docker >/dev/null; then curl -fsSL https://get.docker.com | sh; fi
systemctl enable --now docker
usermod -aG docker "$RUNNER_USER"

echo "==> Config files"
install -d -o root -g docker -m 0750 /etc/shoppos
if [ ! -f /etc/shoppos/api.env ]; then
  KEY="$(openssl rand -base64 48 | tr -d '\n')"
  sed "s|REPLACE_WITH_32_PLUS_RANDOM_CHARACTERS|$KEY|" "$DOCKER_DIR/api.env.example" > /etc/shoppos/api.env
  echo "Created /etc/shoppos/api.env with a new JWT key."
fi
chown root:docker /etc/shoppos/api.env && chmod 0640 /etc/shoppos/api.env
if [ ! -f /etc/shoppos/cloudflared.env ]; then
  cp "$DOCKER_DIR/cloudflared.env.example" /etc/shoppos/cloudflared.env
  echo "!! Edit /etc/shoppos/cloudflared.env and paste your TUNNEL_TOKEN, then re-run this script."
  NEED_TOKEN=1
fi
if [ -f /etc/shoppos/cloudflared.env ]; then
  chown root:docker /etc/shoppos/cloudflared.env && chmod 0640 /etc/shoppos/cloudflared.env
fi

echo "==> Firewall: deny everything inbound, allow SSH from the LAN only"
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$LAN_CIDR" to any port 22 proto tcp
ufw --force enable
ufw status verbose

if [ "${NEED_TOKEN:-0}" = "1" ]; then
  echo "Stopped before starting the tunnel. Add the token, then run this script again."
  exit 1
fi

echo "==> Start the tunnel and the web server (the API starts on the first deploy)"
docker compose -f "$DOCKER_DIR/docker-compose.yml" up -d web tunnel
echo "Done. Restart the runner so it picks up the docker group:"
echo "  cd ~/actions-runner-shoppos && sudo ./svc.sh restart"
