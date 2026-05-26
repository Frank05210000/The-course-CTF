#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

ensure_flag
compose up -d --force-recreate web

echo "Runtime state reset. Flag file preserved at $FLAG_FILE."
