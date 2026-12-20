#!/usr/bin/env bash
# One-time server setup. Run from the repo after cloning and installing Caddy and the .NET SDK:
#   cd ~/projects/CommunityProjIII/deploy/server
#   sudo ./setup-server.sh "$(whoami)"
# The argument is the user that runs the GitHub Actions runner.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo."; exit 1; fi
RUNNER_USER="${1:?usage: sudo ./setup-server.sh <runner-user>}"
DEPLOY_DIR="$(cd "$(dirname "$0")" && pwd)"

id "$RUNNER_USER" >/dev/null 2>&1 || { echo "User '$RUNNER_USER' does not exist."; exit 1; }
command -v caddy >/dev/null || { echo "Install Caddy first (docs/DEPLOY.md, step 2)."; exit 1; }
command -v dotnet >/dev/null || { echo "Install the .NET 10 SDK first (docs/DEPLOY.md, step 2)."; exit 1; }

echo "==> Service account and folders"
id shoppos >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin shoppos
install -d -o "$RUNNER_USER" -g shoppos -m 0750 /opt/shoppos/api
install -d -o shoppos -g shoppos -m 0750 /var/lib/shoppos
install -d -o root -g root -m 0750 /etc/shoppos
install -d -o "$RUNNER_USER" -g "$RUNNER_USER" -m 0755 /var/www/shoppos-app /var/www/shoppos-site

echo "==> API environment file"
if [ ! -f /etc/shoppos/api.env ]; then
  JWT_KEY="$(openssl rand -base64 48 | tr -d '\n')"
  cat > /etc/shoppos/api.env <<ENV
ASPNETCORE_ENVIRONMENT=Production
ASPNETCORE_URLS=http://127.0.0.1:5000
Jwt__Key=$JWT_KEY
ShopPos__DatabasePath=/var/lib/shoppos/shoppos.db
Cors__AllowedOrigins__0=https://app.comproj.samstack.site
ENV
  chmod 0600 /etc/shoppos/api.env
  echo "Created /etc/shoppos/api.env with a new JWT key."
else
  echo "Keeping existing /etc/shoppos/api.env."
fi

echo "==> systemd service"
install -m 0644 "$DEPLOY_DIR/shoppos-api.service" /etc/systemd/system/shoppos-api.service
systemctl daemon-reload
systemctl enable shoppos-api

echo "==> Sudo rights for the runner (restart API and reload Caddy only)"
sed "s/__RUNNER_USER__/$RUNNER_USER/g" "$DEPLOY_DIR/sudoers-shoppos" > /etc/sudoers.d/shoppos-deploy
chmod 0440 /etc/sudoers.d/shoppos-deploy
visudo -cf /etc/sudoers.d/shoppos-deploy

echo "==> Caddy (HTTPS for all three sites)"
install -m 0644 "$DEPLOY_DIR/Caddyfile" /etc/caddy/Caddyfile
caddy validate --config /etc/caddy/Caddyfile
systemctl enable caddy
systemctl reload caddy || systemctl restart caddy

echo "==> Firewall: SSH, HTTP, HTTPS only. Port 5000 stays closed."
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw deny 5000/tcp
ufw --force enable
ufw status verbose

echo "Done. Next: register the runner and push to main (docs/DEPLOY.md, steps 4-6)."
