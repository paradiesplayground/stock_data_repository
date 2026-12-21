#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

# Retired 2026-12-21: the stack is parked (see scripts/retire-unraid.sh). A deploy
# would start every container again, so it now refuses unless asked explicitly.
if [ "${STOCK_REPO_FORCE_DEPLOY:-0}" != "1" ]; then
  echo "update-unraid: the stock data repository is retired; nothing was started." >&2
  echo "update-unraid: set STOCK_REPO_FORCE_DEPLOY=1 (or run scripts/retire-unraid.sh --resume) to bring it back." >&2
  exit 0
fi

git pull --ff-only origin main
docker compose -p stock_data_repo build contract-test migrate
docker compose -p stock_data_repo up -d --force-recreate migrate api worker mcp
docker compose -p stock_data_repo restart tunnel
docker compose -p stock_data_repo ps
docker inspect --format '{{.Name}} memory={{.HostConfig.Memory}} oom_killed={{.State.OOMKilled}} restarts={{.RestartCount}}' stock-data-postgres stock-data-api stock-data-worker stock-data-mcp stock-data-tunnel
