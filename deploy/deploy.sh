#!/usr/bin/env bash
# Rebuilds the three containers from this checkout and restarts them. Needs only Docker.
set -euo pipefail
cd "$(dirname "$0")/docker"
set -a; . ./.env; set +a
[ -f /etc/shoppos/api.env ] || { echo "Missing /etc/shoppos/api.env. Run deploy/bootstrap.sh once with sudo."; exit 1; }

COMPOSE="docker compose -f docker-compose.yml"
$COMPOSE build
$COMPOSE up -d --remove-orphans

echo "Waiting for the API..."
for i in $(seq 1 30); do
  if $COMPOSE exec -T web wget -qO- http://api:5071/health; then
    echo
    echo "API:    http://${SERVER_HOST}:${API_PORT}"
    echo "Portal: http://${SERVER_HOST}:${WEB_PORT}"
    echo "Site:   http://${SERVER_HOST}:${SITE_PORT}"
    docker image prune -f
    exit 0
  fi
  sleep 2
done
$COMPOSE logs --tail=80 api
exit 1
