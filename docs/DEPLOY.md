# Deploying ShopPos (Docker + Cloudflare Tunnel)

Everything runs in containers on one server, on your LAN. Nothing is open to the internet.
Cloudflare Tunnel is the only way in: a small container makes an outbound connection to Cloudflare, and Cloudflare forwards the three public addresses through it.

| Address | Container | Source |
|---|---|---|
| https://api.comproj.samstack.site | `api` | `backend/` (deploy-api.yml) |
| https://app.comproj.samstack.site | `web` (port 8471) | Flutter build, in the `shoppos-app` volume (deploy-app.yml) |
| https://comproj.samstack.site | `web` (port 8472) | `site/`, in the `shoppos-site` volume (deploy-site.yml) |

## Ports

| Port | Where | Reachable from |
|---|---|---|
| none published | host | nothing outside the server |
| 5071 | `api` container | the Docker network only |
| 8471 | `web` container (portal) | the Docker network only |
| 8472 | `web` container (site) | the Docker network only |
| 22 (SSH) | host | your LAN only (firewall) |

Nothing is published to the host, so Docker opens no ports on your machine. The firewall denies all inbound traffic and allows SSH from the LAN only.

## 1. Cloudflare account (once)

1. Create a free Cloudflare account and add `samstack.site`.
2. At your domain registrar, replace the nameservers with the two Cloudflare gives you. This can take a few hours.
3. Delete any existing A or CNAME records for `api.comproj`, `app.comproj`, and `comproj`. The tunnel creates them for you.
4. In Cloudflare: **Zero Trust → Networks → Tunnels → Create a tunnel → Cloudflared**. Name it `shoppos`. Copy the token it shows.
5. Under **Public hostnames**, add three rows:

| Subdomain | Domain | Service type | URL |
|---|---|---|---|
| api.comproj | samstack.site | HTTP | `api:5071` |
| app.comproj | samstack.site | HTTP | `web:8471` |
| comproj | samstack.site | HTTP | `web:8472` |

The URLs use container names, which work because the tunnel runs on the same Docker network.

## 2. Dev machine: push the repo

```bash
cd ~/shop-pos
git add -A && git commit -m "Cloudflare Tunnel deploy, no public ports"
git push origin main
```

## 3. Server: clone the repo

```bash
sudo apt update && sudo apt install -y git curl openssl ufw
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/Sam-Builds/CommunityProjIII.git
cd CommunityProjIII
```

## 4. Server: register the GitHub runner

On GitHub: **Settings → Actions → Runners → New self-hosted runner → Linux x64**. Use the commands it shows:

```bash
mkdir -p ~/actions-runner-shoppos && cd ~/actions-runner-shoppos
# paste the download and tar commands from GitHub
./config.sh --url https://github.com/Sam-Builds/CommunityProjIII \
  --token <TOKEN_FROM_GITHUB> --name shoppos-server --labels shoppos --unattended --replace
sudo ./svc.sh install "$(whoami)"
sudo ./svc.sh start
```

## 5. Server: one-time setup

If your LAN isn't `192.168.x.x`, set your range first (for example `LAN_CIDR=10.0.0.0/8`).

```bash
cd ~/projects/CommunityProjIII/deploy/docker
sudo ./server-setup.sh "$(whoami)"
```

The script stops and asks for the tunnel token the first time. Add it, then run the script again:

```bash
sudo nano /etc/shoppos/cloudflared.env       # paste TUNNEL_TOKEN=...
sudo ./server-setup.sh "$(whoami)"
cd ~/actions-runner-shoppos && sudo ./svc.sh restart
```

## 6. Deploy

Push to `main`, or run the workflows from the **Actions** tab. The API, portal, and site deploy as described above.

## 7. Check

On the server:

```bash
docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml ps
docker compose -f ~/projects/CommunityProjIII/deploy/docker/docker-compose.yml logs --tail=20 tunnel
sudo ss -tlnp | grep -E ':(80|443|5071|8471|8472)\b' || echo "nothing listening on public ports: good"
```

The `tunnel` log should show "Registered tunnel connection". The `ss` check should print the "good" line.

From any network, including your phone on mobile data:

```bash
curl -s https://api.comproj.samstack.site/health
curl -sI https://app.comproj.samstack.site | head -1
curl -sI https://comproj.samstack.site | head -1
```

## Day to day

- Deploy: push to `main`.
- Restart the tunnel: `docker compose -f ... restart tunnel`
- Change API settings: edit `/etc/shoppos/api.env`, then `docker compose -f ... up -d --force-recreate api`
- Logs: `docker compose -f ... logs -f api`

## Backups

```bash
mkdir -p ~/shoppos-backups
(crontab -l 2>/dev/null; echo '0 2 * * * docker run --rm -v shoppos-data:/data:ro -v $HOME/shoppos-backups:/backup alpine sh -c "tar czf /backup/shoppos-\$(date +\%F).tar.gz -C /data ." && find $HOME/shoppos-backups -name "shoppos-*.tar.gz" -mtime +14 -delete') | crontab -
```

## Security notes

- Only the tunnel reaches the internet, and only for the three hostnames above.
- Change the admin password and PIN before you share the addresses.
- The runner user is in the `docker` group, which is effectively root. Keep the repo private.
