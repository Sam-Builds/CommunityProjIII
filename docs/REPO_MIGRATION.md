# Code changes for the Docker deploy (for the coding agent)

Read GEMINI.md first. Confirm it has content. If it's empty, stop and tell me.

Don't change app features. Make only these changes.

## Backend

- **Database path:** read it from config key `ShopPos:DatabasePath` (env `ShopPos__DatabasePath`, set to `/data/shoppos.db` in the container). Keep the current default for development.
- **CORS:** add a named policy "Portal" that allows origins listed in `Cors:AllowedOrigins` (an array; the container sets `https://app.comproj.samstack.site`). No wildcard. Allow the `Authorization` and `Content-Type` headers and the GET, POST, PUT, and DELETE methods.
- **Stop serving the web app from the API:** remove `UseDefaultFiles`, `UseStaticFiles`, and the `MapFallbackToFile` to `index.html`, and remove the `wwwroot` copy step. Keep the `/api` catch-all that returns 404 JSON.
- **Health endpoint:** add `GET /health`, anonymous, returning `200` with `{"status":"ok"}`. The deploy workflow calls it.
- **Login rate limit:** after 10 failed login attempts for the same username within 15 minutes, return `429 Too Many Requests`.
- **Listen address:** the container sets `ASPNETCORE_URLS=http://+:5000`. Keep that as the default for production. Remove any hard-coded `127.0.0.1` binding.

Tests to add or update:
- CORS allows `https://app.comproj.samstack.site` and rejects another origin.
- `GET /health` returns 200 with no token.
- `GET /api/unknown` returns 404 JSON.
- The 11th failed login returns 429.
- Remove any test that expects the API to serve `index.html`.

## Clients

- Set the default API address to `https://api.comproj.samstack.site` in `frontend/kiosk/lib/main.dart` and `frontend/mobile/lib/main.dart`.
- Keep `--dart-define=API_BASE_URL=...` as an override.
- Remove the Caddy internal-CA certificate steps from the kiosk and mobile docs. The public domain uses a normal certificate.

## Verify

- `dotnet test backend/ShopPos.slnx -c Release`
- `docker build -f backend/api/Dockerfile -t shoppos-api:test backend` (must succeed)
- `flutter analyze` and `flutter test` in `frontend/shared`, `frontend/web`, `frontend/kiosk`, and `frontend/mobile`
- `flutter build web --release --base-href / --dart-define=API_BASE_URL=https://api.comproj.samstack.site`

## Report

Show me the output of each command above, and the list of files you changed.
