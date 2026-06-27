#!/usr/bin/env bash
set -euo pipefail

export HERMES_HOME="/Users/apple/Desktop/Mac_Project/hermes/home"
export VIRTUAL_ENV="$HERMES_HOME/hermes-agent/venv"
export PATH="$VIRTUAL_ENV/bin:$HERMES_HOME/hermes-agent/node_modules/.bin:$HERMES_HOME/node/bin:/Users/apple/.local/bin:/Users/apple/.npm-global/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
BOOT_LOG_DIR="/Users/apple/Library/Logs/Hermes"

unset PYTHONPATH
unset PYTHONHOME

mkdir -p "$BOOT_LOG_DIR"
{
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] launchd wrapper start"
  echo "HERMES_HOME=$HERMES_HOME"
  echo "VIRTUAL_ENV=$VIRTUAL_ENV"
  test -x "$VIRTUAL_ENV/bin/python" && echo "python=ok" || echo "python=missing"
} >> "$BOOT_LOG_DIR/gateway.launchd.debug.log" 2>&1

cd "$HERMES_HOME"
exec "$VIRTUAL_ENV/bin/python" -m hermes_cli.main gateway run --replace
