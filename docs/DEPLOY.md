# Deploying ShopPos

One repo, three deployments, all on one server.

| Site | Built from | Served by | Workflow |
|---|---|---|---|
| `https://api.comproj.samstack.site` | `backend/` | systemd service on `127.0.0.1:5000`, proxied by Caddy | `deploy-api.yml` |
| `https://app.comproj.samstack.site` | `frontend/web/` | static files in `/var/www/shoppos-app` | `deploy-app.yml` |
| `https://comproj.samstack.site` | `site/` | static files in `/var/www/shoppos-site` | `deploy-site.yml` |

The kiosk and the Android app are not hosted. They are built and installed on devices.

## Ports

| Port | Used by | Open to the internet? |
|---|---|---|
| 22 (SSH) | You, for admin | Yes. Consider restricting to your IP. |
| 80 (HTTP) | Caddy: redirect and certificate checks | Yes |
| 443 (HTTPS) | Caddy: all three sites | Yes |
| 5000 (API) | ASP.NET Core, localhost only | No. Firewall blocks it. |
| none | GitHub runner connects outward to GitHub | No inbound port needed |

## 1. DNS and router (do this first)

At your DNS provider for `samstack.site`, create three A records that point to the server's public IP:

- `api.comproj` → server public IP
- `app.comproj` → server public IP
- `comproj` → server public IP

If the server is behind a home router, forward ports 80 and 443 from the router to the server's LAN IP. Caddy needs both ports reachable from the internet to get certificates.

Check the public IP with: `curl -s ifconfig.me`

## 2. Install prerequisites on the server

Git and curl:
```bash
sudo apt update && sudo apt install -y git curl
```

Caddy (official repository):
```bash
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt update && sudo apt install -y caddy
```

.NET 10 SDK (try apt first; if the package is missing, use Microsoft's install script from learn.microsoft.com/dotnet):
```bash
sudo apt install -y dotnet-sdk-10.0
dotnet --version
```

Flutter is installed by the workflow itself, so you don't need it on the server.

## 3. Clone the repo

```bash
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/Sam-Builds/CommunityProjIII.git
cd CommunityProjIII
```

## 4. Register the GitHub runner

On GitHub: repo → **Settings → Actions → Runners → New self-hosted runner → Linux x64**. GitHub shows the download and token commands. Run them in a new folder:

```bash
mkdir -p ~/actions-runner-shoppos && cd ~/actions-runner-shoppos
# Paste the download and extract commands GitHub shows. They include the current version.
./config.sh --url https://github.com/Sam-Builds/CommunityProjIII \
  --token <TOKEN_FROM_GITHUB> \
  --name shoppos-server \
  --labels shoppos \
  --unattended --replace
sudo ./svc.sh install "$(whoami)"
sudo ./svc.sh start
sudo ./svc.sh status
```

The runner needs the `shoppos` label. The workflows only run on runners with it, so the runner doesn't pick up jobs from your other projects.

Keep the repo private. A self-hosted runner runs whatever code is pushed to the repo, so only people you trust should be able to push.

## 5. One-time server setup

```bash
cd ~/projects/CommunityProjIII/deploy/server
sudo ./setup-server.sh "$(whoami)"
```

This creates the `shoppos` service account and folders, generates a JWT key in `/etc/shoppos/api.env`, installs the API service, Caddy config, and firewall rules, and gives the runner permission to restart only the API.

Check the firewall afterward. Port 5000 must not appear as allowed:
```bash
sudo ufw status verbose
```

## 6. Deploy all three

Push to `main`. Each workflow runs only when its folder changes, or run them by hand:

```bash
# Option A: from your dev machine, after committing
git push origin main

# Option B: run each workflow manually (needs the GitHub CLI, gh)
gh workflow run deploy-api.yml
gh workflow run deploy-app.yml
gh workflow run deploy-site.yml
```

Watch the runs under the **Actions** tab on GitHub.

## 7. Check it

```bash
curl -s https://api.comproj.samstack.site/health          # {"status":"ok"} or similar
curl -sI https://app.comproj.samstack.site | head -1      # HTTP/2 200
curl -sI https://comproj.samstack.site | head -1          # HTTP/2 200
curl -s -o /dev/null -w '%{http_code}\n' https://api.comproj.samstack.site/api/settings   # 401 means the API is up and asking for login
```

Then open the three sites in a browser. Sign in to the portal with the admin account you set up in phase 6, not the development logins.

## Backups

Once the reorganized files are in `deploy/server/`, install the daily backup timer:
```bash
sudo cp ~/projects/CommunityProjIII/deploy/server/backup-sqlite.sh /usr/local/bin/shoppos-backup.sh
sudo chmod +x /usr/local/bin/shoppos-backup.sh
sudo cp ~/projects/CommunityProjIII/deploy/server/shoppos-backup.service /etc/systemd/system/
sudo cp ~/projects/CommunityProjIII/deploy/server/shoppos-backup.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now shoppos-backup.timer
systemctl list-timers | grep shoppos
```
Check the script's paths match `/var/lib/shoppos/shoppos.db` before enabling it.

## Updating

Commit and push to `main`. Only the workflow for the folder you changed runs.
