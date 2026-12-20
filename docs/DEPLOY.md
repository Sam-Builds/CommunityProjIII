# Deploying ShopPos (Cloudflare Tunnel)

One repo, three deployments, all on one server behind **Cloudflare Tunnel (`cloudflared`)**.

| Site | Built from | Served by | Workflow |
|---|---|---|---|
| `https://api.comproj.samstack.site` | `backend/` | systemd service on `127.0.0.1:5000` via `cloudflared` | `deploy-api.yml` |
| `https://app.comproj.samstack.site` | `frontend/web/` | `/var/www/shoppos-app` (Caddy `:8080`) via `cloudflared` | `deploy-app.yml` |
| `https://comproj.samstack.site` | `site/` | `/var/www/shoppos-site` (Caddy `:8080`) via `cloudflared` | `deploy-site.yml` |

The kiosk and the Android app are not hosted. They are built and installed on devices.

## Ports

| Port | Used by | Open to the internet? |
|---|---|---|
| 22 (SSH) | You, for admin | Optional (restrict to LAN/admin IP) |
| 5000 (API) | ASP.NET Core, `127.0.0.1` only | No |
| 8080 (Static) | Caddy local static server, `127.0.0.1` only | No |
| none | `cloudflared` & GitHub runner connect outward | No inbound web ports needed |

## 1. Cloudflare Tunnel setup

In Cloudflare Zero Trust → **Networks → Tunnels**, create a tunnel and configure public hostnames:

- `api.comproj.samstack.site` → `http://127.0.0.1:5000`
- `app.comproj.samstack.site` → `http://127.0.0.1:8080`
- `comproj.samstack.site` → `http://127.0.0.1:8080`

No router port forwarding (80/443) or internal CA certificates are needed—Cloudflare manages public TLS certificates automatically.

## 2. Install prerequisites on the server

```bash
sudo apt update && sudo apt install -y git curl caddy dotnet-sdk-10.0
```
Install `cloudflared` following Cloudflare's Linux package instructions and run `sudo cloudflared service install <TUNNEL_TOKEN>`.

## 3. Clone the repo and register the GitHub runner

```bash
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/Sam-Builds/CommunityProjIII.git
```

Register the self-hosted GitHub Actions runner with label `shoppos` (repo → **Settings → Actions → Runners**).

## 4. One-time server setup

```bash
cd ~/projects/CommunityProjIII/deploy/server
sudo ./setup-server.sh "$(whoami)"
```

## 5. Deploy all three

Push to `main` or trigger `deploy-api.yml`, `deploy-app.yml`, and `deploy-site.yml` via GitHub Actions.

## 6. Check it

```bash
curl -s https://api.comproj.samstack.site/health   # {"status":"ok"}
```
