# Deploying ShopPos (Docker)

One repo, three sites, one server. Everything runs in Docker containers, except the GitHub runner, which runs on the host so it can use Docker.

| Address | Served by | Deploy workflow |
|---|---|---|
| https://api.comproj.samstack.site | `api` container (ASP.NET Core), proxied by Caddy | `deploy-api.yml` |
| https://app.comproj.samstack.site | static files in the `shoppos-app` volume, served by Caddy | `deploy-app.yml` |
| https://comproj.samstack.site | static files in the `shoppos-site` volume, served by Caddy | `deploy-site.yml` |

The kiosk and the Android app are not hosted. They are installed on devices.

## Ports

| Port | Used by | Public? |
|---|---|---|
| 22 | SSH | Yes (consider restricting to your IP) |
| 80 | Caddy: redirect and certificate checks | Yes |
| 443 | Caddy: all three sites | Yes |
| 5000 | API inside the Docker network | No. The container doesn't publish it. |

Docker writes its own firewall rules, so `ufw` can't block a port that a container publishes. Only Caddy publishes ports, so that's the only exposure. Don't add `ports:` to the API.

## 1. DNS and router

Create three A records on `samstack.site` pointing to the server's public IP: `api.comproj`, `app.comproj`, and `comproj`.

If the server is behind a home router, forward ports 80 and 443 to it. Caddy needs both reachable from the internet to get certificates.

## 2. Dev machine: push the repo

Make sure the repo on GitHub has the latest code before the server clones it:

```bash
cd ~/shop-pos
git add -A && git commit -m "Docker deploy" 
git push origin main
```

The deploy workflows will queue until the runner is online. That's expected.

## 3. Server: clone the repo

Git is needed; Docker is installed by the setup script.

```bash
sudo apt update && sudo apt install -y git curl openssl ufw
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/Sam-Builds/CommunityProjIII.git
cd CommunityProjIII
```

## 4. Server: register the GitHub runner

On GitHub: repo → **Settings → Actions → Runners → New self-hosted runner → Linux x64**. Copy the download and token commands it shows.

```bash
mkdir -p ~/actions-runner-shoppos && cd ~/actions-runner-shoppos
# paste the download and tar commands from GitHub
./config.sh --url https://github.com/Sam-Builds/CommunityProjIII \
  --token <TOKEN_FROM_GITHUB> \
  --name shoppos-server \
  --labels shoppos \
  --unattended --replace
sudo ./svc.sh install "$(whoami)"
sudo ./svc.sh start
```

The runner has the `shoppos` label, so only ShopPos jobs run on it.

## 5. Server: one-time setup

```bash
cd ~/projects/CommunityProjIII/deploy/docker
sudo ./server-setup.sh "$(whoami)"
```

This installs Docker, adds the runner user to the `docker` group, creates `/etc/shoppos/api.env` with a new JWT key, starts Caddy, and opens ports 80, 443, and SSH.

Then restart the runner so it picks up the new group:

```bash
cd ~/actions-runner-shoppos && sudo ./svc.sh restart
```

## 6. Deploy

The queued workflows start once the runner is online. Watch them in the **Actions** tab. Or run them by hand:

```bash
gh workflow run deploy-api.yml
gh workflow run deploy-app.yml
gh workflow run deploy-site.yml
```

## 7. Check it

```bash
docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml ps
curl -s https://api.comproj.samstack.site/health
curl -sI https://app.comproj.samstack.site | head -1
curl -sI https://comproj.samstack.site | head -1
```

Sign in to the portal with the admin account set up in phase 6, not the development logins.

## Day to day

- Update the API, portal, or site: push to `main`. Only the workflow for the folder you changed runs.
- Change the Caddy config (`deploy/docker/Caddyfile`): on the server, run `docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml restart caddy`. The deploy workflows don't reload Caddy.
- Change the API settings (`/etc/shoppos/api.env`): edit the file, then `docker compose -f .../docker-compose.yml up -d --force-recreate api`.
- Logs: `docker compose -f .../docker-compose.yml logs -f api`

## Backups

The API data lives in the `shoppos-data` volume. Back it up daily, keep 14 days:

```bash
mkdir -p ~/shoppos-backups
(crontab -l 2>/dev/null; echo '0 2 * * * docker run --rm -v shoppos-data:/data:ro -v $HOME/shoppos-backups:/backup alpine sh -c "tar czf /backup/shoppos-\$(date +\%F).tar.gz -C /data ." && find $HOME/shoppos-backups -name "shoppos-*.tar.gz" -mtime +14 -delete') | crontab -
```

Restore (stops the API, replaces the data, starts it again):

```bash
docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml stop api
docker run --rm -v shoppos-data:/data -v $HOME/shoppos-backups:/backup alpine sh -c "rm -rf /data/* && tar xzf /backup/shoppos-YYYY-MM-DD.tar.gz -C /data"
docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml up -d api
```

## Security notes

- The runner user is in the `docker` group. That's effectively root on the server, so only give that account to the runner.
- Keep the repo private. The runner runs whatever is pushed to `main`.
- The API is public. Change the default admin password and PIN first, and keep the login rate limit in the code.
