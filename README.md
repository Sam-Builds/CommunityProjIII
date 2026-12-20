# Shop POS

Inventory, billing, and sales system for small neighborhood shops. Built with **ASP.NET Core Web API + EF Core + SQLite** for the backend and **Flutter** (with a shared Material 3 package) for the **Kiosk**, **Web Portal**, and **Mobile** apps.

## Repository Layout

```text
├── .github/workflows/        deploy-api.yml, deploy-app.yml, deploy-site.yml
├── backend/                  api/, api.Tests/, e2e/, ShopPos.slnx
├── frontend/                 shared/, web/, kiosk/, mobile/
├── site/                     showcase site (static)
├── deploy/
│   ├── server/               Caddyfile, shoppos-api.service, sudoers-shoppos,
│   │                         setup-server.sh, backup-sqlite.sh, shoppos-backup.*
│   └── kiosk/                linux/, windows/
├── docs/                     DEPLOY.md, REPO_MIGRATION.md
├── GEMINI.md
└── README.md
```

## Public Endpoints (Cloudflare Tunnel)

- **API**: `https://api.comproj.samstack.site`
- **Web Portal**: `https://app.comproj.samstack.site`
- **Showcase Site**: `https://comproj.samstack.site`

See [docs/DEPLOY.md](docs/DEPLOY.md) for full server, Cloudflare Tunnel, and GitHub Actions runner setup.

## Building & Installing Each App

All clients default to `https://api.comproj.samstack.site`. Override with `--dart-define=API_BASE_URL=http://127.0.0.1:5000` for local development.

- **Web Portal**:
  ```bash
  cd frontend/web && flutter build web --release --base-href / --dart-define=API_BASE_URL=https://api.comproj.samstack.site
  ```
- **Linux Kiosk** (requires `sudo apt install libsecret-1-dev` to build):
  ```bash
  cd frontend/kiosk && flutter build linux --release --dart-define=API_BASE_URL=https://api.comproj.samstack.site
  ```
- **Windows Kiosk** (run on Windows):
  ```powershell
  cd frontend\kiosk
  flutter build windows --release --dart-define=API_BASE_URL=https://api.comproj.samstack.site
  ```
- **Android Mobile App** (signing keystore in `~/.config/shoppos/`):
  ```bash
  cd frontend/mobile && flutter build apk --release --dart-define=API_BASE_URL=https://api.comproj.samstack.site
  ```
- **iOS Mobile App** (run on macOS with Xcode):
  ```bash
  cd frontend/mobile && flutter pub get && cd ios && pod install
  ```

## Kiosk Setup

- **Windows** (`deploy/kiosk/windows/setup-assigned-access.ps1`): Assigned Access (Windows Pro/Enterprise) with Microsoft Edge pointed at `https://app.comproj.samstack.site`.
- **Linux** (`deploy/kiosk/linux/shoppos-kiosk.service`): Systemd user service launching `/opt/shoppos/kiosk/kiosk --kiosk` with `Restart=always`. Press `Ctrl+Alt+F3` for maintenance TTY.

## Database Backup & Restore

- Automated daily SQLite online backups via `deploy/server/backup-sqlite.sh` and `shoppos-backup.timer` (14-day retention).
- Restore by stopping `shoppos-api`, copying the backup to `/var/lib/shoppos/shoppos.db`, fixing ownership (`shoppos:shoppos`), and restarting `shoppos-api`.
