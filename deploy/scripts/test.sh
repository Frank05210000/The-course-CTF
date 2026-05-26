#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

require_command curl

body=$(curl -fsS "$BASE_URL/")
if printf '%s' "$body" | grep -q "Artifact Relay"; then
  echo "OK: $BASE_URL is serving Artifact Relay."
else
  echo "Health check failed: response did not contain Artifact Relay." >&2
  exit 1
fi
