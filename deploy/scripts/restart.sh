#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

ensure_flag
compose restart web

echo "Artifact Relay restarted at $BASE_URL"
