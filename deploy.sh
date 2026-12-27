#!/bin/bash
set -euo pipefail

cd ~/go-han

echo "[deploy] git pull..."
git fetch origin
git rebase origin/main

echo "[deploy] building & restarting backend/frontend..."
docker compose up -d --build --no-deps backend frontend

# Recreate Caddy so that changes to the Caddyfile take effect.
echo "[deploy] restarting caddy..."
docker compose up -d --no-deps --force-recreate caddy

echo "[deploy] done."
docker compose ps
