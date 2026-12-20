# Shop POS

Inventory, billing, and sales system for small neighborhood shops. Built as a community/societal course project using **ASP.NET Core Web API + EF Core + SQLite** for the backend and **Flutter** (with a shared Material 3 package) for the **Kiosk**, **Web Portal**, and **Mobile** apps.

## What the System Does

- **Counter Kiosk (Windows & Linux):** Full-screen billing with USB barcode scanner support, hold/resume bills, manager-PIN discount guard above 10%, shift cash drawer open/close reconciliation, and Cash / Card / UPI / Other payment tracking.
- **Web Portal (Flutter Web):** Role-aware management portal served directly by the API server for Admin, Cashier, and Stock Keeper roles (dashboard charts, products, categories, inventory adjustments, sales, reports, users, audit log, and shop settings).
- **Mobile App (Android & iOS):** Camera barcode scanning, stock-in receiving, low-stock alerts, product search, offline product/low-stock caching, and cashier price-check (no sales on mobile).

## Architecture

```text
+--------------------+     +--------------------+     +--------------------+
|  Kiosk App         |     |  Web Portal        |     |  Mobile App        |
|  (Windows / Linux) |     |  (Flutter Web)     |     |  (Android / iOS)   |
+---------+----------+     +---------+----------+     +---------+----------+
          |                          |                          |
          |        HTTPS (Caddy) or HTTP on Shop LAN            |
          +--------------------------+--------------------------+
                                     |
                                     v
                  +-------------------------------------+
                  |  Caddy Reverse Proxy (:443, opt.)   |
                  +------------------+------------------+
                                     |
                                     v
                  +-------------------------------------+
                  |  ASP.NET Core Web API (:5000)       |
                  |  - JWT Auth (Admin/Cashier/Stock)   |
                  |  - Serves Web Portal from wwwroot/  |
                  |  - EF Core + SQLite                 |
                  +------------------+------------------+
                                     |
                                     v
                  +-------------------------------------+
                  |  /var/lib/shoppos/shoppos.db        |
                  |  + Daily backups (/var/backups/...) |
                  +-------------------------------------+
```

All Flutter apps import `/frontend/shared` for Material 3 light/dark theme tokens, `ApiClient`, models, `RoleGate`, `PlatformCapabilities`, and Indian Rupee (`₹`) paise formatting.

## Server Setup from Scratch (Ubuntu / Kubuntu Linux)

1. **Find the server's LAN IP** (give the counter a static DHCP lease on the shop router):
   ```bash
   hostname -I
   ```
   Assume `192.168.1.50` below; replace with your actual LAN IP.

2. **Publish the API & Web Portal**:
   ```bash
   cd frontend/web
   flutter build web --release --base-href /
   rm -rf ../../backend/api/wwwroot && mkdir -p ../../backend/api/wwwroot
   cp -r build/web/* ../../backend/api/wwwroot/

   cd ../../backend
   dotnet publish api/ShopPos.Api.csproj -c Release -o /opt/shoppos/api
   ```

3. **Create the service user, data directory, and JWT secret**:
   ```bash
   sudo useradd --system --no-create-home --shell /usr/sbin/nologin shoppos
   sudo mkdir -p /var/lib/shoppos /var/backups/shoppos /etc/shoppos /opt/shoppos/deploy
   sudo chown -R shoppos:shoppos /var/lib/shoppos /var/backups/shoppos

   # Generate a strong 32+ character JWT signing key (never commit this)
   JWT_KEY="$(openssl rand -base64 48)"
   echo "Jwt__Key=$JWT_KEY" | sudo tee /etc/shoppos/api.env > /dev/null
   sudo chmod 600 /etc/shoppos/api.env
   ```
   The API refuses to start in `Production` if `Jwt:Key` is missing, under 32 characters, or still the development default.

4. **Rotate the seeded admin password & PIN before first shop use**:
   ```bash
   sudo -u shoppos env ASPNETCORE_ENVIRONMENT=Production \
     Jwt__Key="$(grep Jwt__Key /etc/shoppos/api.env | cut -d= -f2-)" \
     ConnectionStrings__DefaultConnection="Data Source=/var/lib/shoppos/shoppos.db" \
     /opt/shoppos/api/ShopPos.Api --reset-admin "YourStrongPass!" "4829"
   ```

5. **Install and start the systemd service**:
   ```bash
   sudo cp deploy/shoppos-api.service /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now shoppos-api.service
   sudo systemctl status shoppos-api.service
   ```

6. **Enable local HTTPS with Caddy & lock down firewall (required for LAN)**:
   - Install Caddy (`sudo apt install caddy`), copy `deploy/Caddyfile` to `/etc/caddy/Caddyfile`, update `192.168.1.50` to your server's LAN IP, and run `sudo systemctl restart caddy`.
   - Kestrel binds only to `127.0.0.1:5000`. Block port 5000 from Wi-Fi and allow only port 443:
     ```bash
     sudo ufw allow 443/tcp
     sudo ufw deny 5000/tcp
     sudo ufw enable
     ```
   - **Install Caddy's root CA** (`/var/lib/caddy/.local/share/caddy/pki/authorities/local/root.crt`) on every client:
     - **Android**: Copy `root.crt` to the phone -> **Settings > Security > Encryption & credentials > Install a certificate > CA certificate** (user CA). Without this, the Android app refuses to connect (`CERTIFICATE_VERIFY_FAILED`).
     - **Linux kiosk (Kubuntu)**: `sudo cp root.crt /usr/local/share/ca-certificates/caddy-local.crt && sudo update-ca-certificates`.
     - **Windows kiosk**: `certutil -addstore -f "ROOT" root.crt` (or double-click `root.crt` -> Local Machine -> Trusted Root Certification Authorities).

## Building & Installing Each App

Replace `https://192.168.1.50` with your server's HTTPS LAN address:

- **Web Portal** (served at `https://192.168.1.50/`):
  ```bash
  cd frontend/web && flutter build web --release --base-href /
  ```
- **Linux Kiosk** (requires `sudo apt install libsecret-1-dev` to build):
  ```bash
  cd frontend/kiosk && flutter build linux --release --dart-define=API_BASE_URL=https://192.168.1.50
  # Copy bundle: frontend/kiosk/build/linux/x64/release/bundle/ -> /opt/shoppos/kiosk/
  ```
- **Windows Kiosk** (run on a Windows machine):
  ```powershell
  cd frontend\kiosk
  flutter build windows --release --dart-define=API_BASE_URL=https://192.168.1.50
  # Copy entire folder: frontend\kiosk\build\windows\x64\runner\Release\
  ```
- **Android Mobile App**:
  - Signing keystore & `key.properties` live outside the repo at `~/.config/shoppos/`.
  ```bash
  cd frontend/mobile && flutter build apk --release --dart-define=API_BASE_URL=https://192.168.1.50
  # Output: frontend/mobile/build/app/outputs/flutter-apk/app-release.apk
  ```
- **iOS Mobile App** (run on macOS with Xcode):
  ```bash
  cd frontend/mobile && flutter pub get && cd ios && pod install
  open Runner.xcworkspace # Select signing team, then: flutter build ios
  ```

## Kiosk Setup

### Windows (Assigned Access with Microsoft Edge)
- **Choice & rationale:** Windows Assigned Access pointing Microsoft Edge (kiosk mode) at the web portal / kiosk URL is chosen over a custom shell replacement because it is natively supported, locks Alt+Tab/Win keys at the OS level, and automatically restarts Edge if closed. *(Alternative: launch `kiosk.exe --kiosk` via a custom shell or startup task.)*
- **Requirements:** **Windows 10/11 Pro or Enterprise** (Home edition does not include Assigned Access).
- **Steps** (see `deploy/kiosk-windows/setup-assigned-access.ps1`):
  1. Create a local standard user (e.g. `CashierKiosk`).
  2. Open **Settings > Accounts > Other users > Set up a kiosk (Assigned access)** *(menu names vary slightly across Windows 22H2/23H2/24H2 builds)*.
  3. Select `CashierKiosk`, choose **Microsoft Edge**, set **As a digital sign or interactive display**, and enter `https://192.168.1.50`.
  4. Reboot and test on a Windows machine or VM before counter deployment.

### Linux (Kubuntu / Ubuntu)
- **Choice & rationale:** A **systemd user service** (`deploy/kiosk-linux/shoppos-kiosk.service`) is used instead of a desktop `.desktop` autostart entry because systemd provides reliable `Restart=always` crash recovery and clean journald logging.
- **Steps**:
  1. Copy `frontend/kiosk/build/linux/x64/release/bundle/*` to `/opt/shoppos/kiosk/`.
  2. Enable autologin for the kiosk user in SDDM/LightDM (`/etc/sddm.conf.d/autologin.conf`).
  3. Install `deploy/kiosk-linux/shoppos-kiosk.service` to `~/.config/systemd/user/shoppos-kiosk.service` and run:
     ```bash
     systemctl --user enable --now shoppos-kiosk.service
     ```
  4. **Maintenance access:** Press `Ctrl+Alt+F3` to switch to a TTY, sign in as an admin user, and run `systemctl --user stop shoppos-kiosk.service` (or `sudo systemctl stop sddm`). Press `Ctrl+Alt+F1` / `F2` to return.

## Database Backup & Restore

Daily backups run via `deploy/backup-sqlite.sh` and `deploy/shoppos-backup.timer` (02:00 daily, 14-day retention):
```bash
sudo cp deploy/backup-sqlite.sh /opt/shoppos/deploy/
sudo cp deploy/shoppos-backup.service deploy/shoppos-backup.timer /etc/systemd/system/
sudo systemctl enable --now shoppos-backup.timer
```

**Manual backup:**
```bash
/opt/shoppos/deploy/backup-sqlite.sh /var/lib/shoppos/shoppos.db /var/backups/shoppos 14
```

**Restore from a backup:**
```bash
sudo systemctl stop shoppos-api.service
sudo cp /var/backups/shoppos/shoppos-YYYYMMDDTHHMMSSZ.db /var/lib/shoppos/shoppos.db
sudo chown shoppos:shoppos /var/lib/shoppos/shoppos.db
sudo systemctl start shoppos-api.service
```

## Known Limitations

- Windows release build (`flutter build windows --release`) and iOS build (`flutter build ios`) require Windows and macOS hosts respectively and were not compiled on Linux.
- Shift open/close state on the Kiosk is currently tracked per-session on the counter rather than persisted to a dedicated backend shift table.
- Web Portal `Devices` list in Settings is read-only placeholder status.
- Mobile Bluetooth scanner pairing is a placeholder (`Not paired`); phone camera scanning is active.
