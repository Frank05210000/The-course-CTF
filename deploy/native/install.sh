#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo bash install.sh" >&2
  exit 1
fi

DEPLOY_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
WEB_ROOT="$DEPLOY_ROOT/web"
APP_DIR="/srv/app"
SERVICE_FILE="/etc/systemd/system/artifact-relay.service"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required. Install it with: sudo apt install -y python3" >&2
  exit 1
fi

if [ ! -f "$WEB_ROOT/flag" ]; then
  echo "Missing $WEB_ROOT/flag" >&2
  echo "Create it first: cp $WEB_ROOT/flag.example $WEB_ROOT/flag" >&2
  exit 1
fi

if ! id artifact-relay >/dev/null 2>&1; then
  useradd --system --home-dir "$APP_DIR" --shell /usr/sbin/nologin artifact-relay
fi

systemctl stop artifact-relay 2>/dev/null || true

mkdir -p "$APP_DIR" "$APP_DIR/state" "$APP_DIR/public"
cp "$WEB_ROOT/app.py" "$APP_DIR/app.py"
rm -rf "$APP_DIR/projects"
cp -R "$WEB_ROOT/projects" "$APP_DIR/projects"
cp "$WEB_ROOT/flag" /flag
cp "$DEPLOY_ROOT/native/artifact-relay.service" "$SERVICE_FILE"

chown -R root:root "$APP_DIR"
chmod -R go-w "$APP_DIR"
chown -R artifact-relay:artifact-relay "$APP_DIR/state" "$APP_DIR/public"
chmod 755 "$APP_DIR" "$APP_DIR/projects"
chmod 755 "$APP_DIR/state" "$APP_DIR/public"
chmod 444 /flag

systemctl daemon-reload
systemctl enable --now artifact-relay

echo "Artifact Relay is running."
echo "Check it with: systemctl status artifact-relay --no-pager"
