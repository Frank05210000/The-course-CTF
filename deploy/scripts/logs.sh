#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/lib.sh"

if [ "${1:-}" = "-f" ] || [ "${1:-}" = "--follow" ]; then
  compose logs -f web
else
  compose logs --tail="${TAIL:-120}" web
fi
