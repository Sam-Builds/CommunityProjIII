# Repo migration (for the coding agent)

Read GEMINI.md first. Confirm it has content. If it's empty, stop and tell me.

This phase reorganizes the repo and changes three things in the code so the three subdomains work. Don't change app features.

## 1. Folder layout

Target layout:
```
CommunityProjIII/
├── .github/workflows/        deploy-api.yml, deploy-app.yml, deploy-site.yml
├── backend/                  api/, api.Tests/, e2e/, ShopPos.slnx
├── frontend/                 shared/, web/, kiosk/, mobile/
├── site/                     showcase site (static)
├── deploy/
│   ├── server/               Caddyfile, shoppos-api.service, sudoers-shoppos,
│   │                         setup-server.sh, backup-sqlite.sh, shoppos-backup.*
│   └── kiosk/                linux/, windows/
├── docs/                     DEPLOY.md, this file
├── .gitignore
├── GEMINI.md
└── README.md
```

Do this with `git mv` so history is kept:
- Move `deploy/Caddyfile`, `deploy/shoppos-api.service`, `deploy/backup-sqlite.sh`, `deploy/shoppos-backup.service`, `deploy/shoppos-backup.timer` into `deploy/server/`. Don't overwrite the new `deploy/server/Caddyfile` or `shoppos-api.service` from the bundle. Keep the bundle versions.
- Move `deploy/kiosk-linux` to `deploy/kiosk/linux` and `deploy/kiosk-windows` to `deploy/kiosk/windows`.
- Delete `treerep.txt` from the repo.
- Make sure the new `.gitignore` and the `.github/` and `docs/` files from the bundle are in place.

Remove build output from git without deleting it from disk:
```bash
git ls-files | grep -E '(^|/)(bin|obj|build|\.dart_tool|TestResults|wwwroot)/' | xargs -r git rm -r --cached -q
git ls-files '*.iml' | xargs -r git rm --cached -q
```

Update the README so it points to `docs/DEPLOY.md` and shows the new folder layout. Replace any mention of `192.168.x.x` or `http://...:5000` with the domain addresses below.

## 2. Backend changes

- **Database path:** read it from config key `ShopPos:DatabasePath` (environment variable `ShopPos__DatabasePath`). Keep the current default for development.
- **CORS:** add a named policy "Portal" that allows origins listed in config `Cors:AllowedOrigins` (an array). No wildcard. Allow the `Authorization` and `Content-Type` headers and the GET, POST, PUT, and DELETE methods. Apply it to the API.
- **Stop serving the web app from the API:** remove the static-file and index.html serving (`UseDefaultFiles`, `UseStaticFiles`, and the `MapFallbackToFile` to index.html). The web app now has its own domain. Keep the `/api` catch-all that returns 404 JSON.
- **Health endpoint:** add `GET /health` that doesn't require login and returns `200` with `{"status":"ok"}`.
- **Login rate limit:** after 10 failed login attempts for the same username in 15 minutes, return `429 Too Many Requests`. The API is now public, so this matters.
- **Production warning:** keep the existing production check. Also log a warning if `ASPNETCORE_ENVIRONMENT` is Production and the API isn't behind HTTPS.
- Keep Kestrel on `127.0.0.1:5000`. Don't bind to `0.0.0.0`.

Tests to add or update:
- CORS allows `https://app.comproj.samstack.site` and rejects another origin.
- `GET /health` returns 200 without a token.
- `GET /api/unknown` returns 404 JSON.
- The 11th failed login returns 429.
- Remove any test that expects the API to serve `index.html`.

## 3. Client addresses

Set the default API address for each app to `https://api.comproj.samstack.site`:
- `frontend/kiosk/lib/main.dart`
- `frontend/mobile/lib/main.dart`
- `frontend/web/lib/main.dart` (keep the `--dart-define` override; the deploy workflow passes it)

Remove the Caddy internal-CA certificate steps from the kiosk and mobile docs. The public domain uses a normal certificate, so devices don't need it. Keep the `--dart-define=API_BASE_URL=...` option for local development.

## 4. Verify

Run and paste the output of:
- `dotnet test backend/ShopPos.slnx -c Release`
- `flutter analyze` and `flutter test` in `frontend/shared`, `frontend/web`, `frontend/kiosk`, and `frontend/mobile`
- `flutter build web --release --base-href / --dart-define=API_BASE_URL=https://api.comproj.samstack.site`
- `dotnet publish backend/api/ShopPos.Api.csproj -c Release -o /tmp/shoppos-publish`

Then `git status` should show no build output, no `.db` files, and no `treerep.txt`.

## 5. Report

Show me:
- the new folder tree (`git ls-files | head -80` or similar)
- what was removed from git and how many files
- the list of backend changes with the test names
- the client addresses you changed
- the output of each command in section 4
