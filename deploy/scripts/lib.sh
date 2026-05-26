#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DEPLOY_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(CDPATH= cd -- "$DEPLOY_DIR/.." && pwd)
WEB_DIR="$DEPLOY_DIR/web"
FLAG_FILE="$WEB_DIR/flag"
FLAG_EXAMPLE="$WEB_DIR/flag.example"
PORT0="${PORT0:-36370}"
BASE_URL="${BASE_URL:-http://127.0.0.1:$PORT0}"

compose() {
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    docker compose -f "$DEPLOY_DIR/docker-compose.yml" "$@"
    return
  fi

  if command -v docker-compose >/dev/null 2>&1; then
    docker-compose -f "$DEPLOY_DIR/docker-compose.yml" "$@"
    return
  fi

  echo "Docker Compose is not available. Run deploy/scripts/install-docker-ubuntu.sh on Ubuntu." >&2
  exit 1
}

ensure_flag() {
  if [ -f "$FLAG_FILE" ]; then
    return
  fi

  cp "$FLAG_EXAMPLE" "$FLAG_FILE"
  echo "Created $FLAG_FILE from flag.example." >&2
  echo "Edit $FLAG_FILE and replace the example flag before hosting." >&2
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}
