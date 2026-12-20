#!/usr/bin/env bash
# One-time server setup for the Docker stack. Run once, from the repo:
#   cd ~/projects/CommunityProjIII/deploy/docker
#   sudo ./server-setup.sh "$(whoami)"
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo."; exit 1; fi
RUNNER_USER="${1:?usage: sudo ./server-setup.sh <runner-user>}"
DOCKER_DIR="$(cd "$(dirname "$0")" && pwd)"
id "$RUNNER_USER" >/dev/null 2>&1 || { echo "User '$RUNNER_USER' does not exist."; exit 1; }

echo "==> Docker (engine + compose plugin)"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker
docker compose version
usermod -aG docker "$RUNNER_USER"

echo "==> API environment file"
install -d -o root -g docker -m 0750 /etc/shoppos
if [ ! -f /etc/shoppos/api.env ]; then
  KEY="$(openssl rand -base64 48 | tr -d '\n')"
  sed "s|REPLACE_WITH_32_PLUS_RANDOM_CHARACTERS|$KEY|" "$DOCKER_DIR/api.env.example" > /etc/shoppos/api.env
  echo "Created /etc/shoppos/api.env with a new JWT key."
else
  echo "Keeping existing /etc/shoppos/api.env."
fi
chown root:docker /etc/shoppos/api.env
chmod 0640 /etc/shoppos/api.env

echo "==> Start Caddy (the API and the sites start on the first deploy)"
docker compose -f "$DOCKER_DIR/docker-compose.yml" up -d caddy

echo "==> Firewall: SSH, HTTP, HTTPS only"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
ufw status verbose

echo "Done. Restart the runner so it picks up the docker group:"
echo "  cd ~/actions-runner-shoppos && sudo ./svc.sh restart"
