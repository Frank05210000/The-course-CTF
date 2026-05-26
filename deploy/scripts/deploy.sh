#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

ensure_flag
compose up -d --build

echo "Artifact Relay is running at $BASE_URL"
