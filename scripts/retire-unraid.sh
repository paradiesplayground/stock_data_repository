#!/bin/sh
# Parks the stock data repository on Unraid without deleting anything.
#
# Stops every container in the stock_data_repo Compose project (tunnel, MCP, API,
# worker, PostgreSQL). Containers use `restart: unless-stopped`, so they stay
# stopped across reboots and the nightly appdata backup. The PostgreSQL files and
# SEC archives under /mnt/user/appdata/stock-data-repository are left untouched.
# Note: the nightly appdata backup excludes stock-data-repository/postgres/, so the
# database itself is not backed up by it.
#
# To bring it back: sh scripts/retire-unraid.sh --resume
set -eu

cd "$(dirname "$0")/.."

PROJECT=stock_data_repo

if [ "${1:-}" = "--resume" ]; then
  docker compose -p "$PROJECT" up -d postgres
  docker compose -p "$PROJECT" up -d migrate api worker mcp tunnel
  docker compose -p "$PROJECT" ps
  exit 0
fi

docker compose -p "$PROJECT" stop tunnel mcp worker api postgres
docker compose -p "$PROJECT" ps --all
echo "retire: stock data repository stopped; data left in place"
