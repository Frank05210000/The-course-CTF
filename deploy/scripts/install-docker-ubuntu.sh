#!/bin/sh
set -eu

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

if [ ! -r /etc/os-release ]; then
  echo "Cannot detect OS. This installer supports Ubuntu only." >&2
  exit 1
fi

. /etc/os-release
if [ "${ID:-}" != "ubuntu" ]; then
  echo "Unsupported OS: ${PRETTY_NAME:-unknown}. This installer supports Ubuntu only." >&2
  exit 1
fi

$SUDO apt-get update
$SUDO apt-get install -y ca-certificates curl gnupg
$SUDO install -m 0755 -d /etc/apt/keyrings

if [ ! -f /etc/apt/keyrings/docker.gpg ]; then
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | $SUDO gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  $SUDO chmod a+r /etc/apt/keyrings/docker.gpg
fi

ARCH=$(dpkg --print-architecture)
CODENAME=${VERSION_CODENAME:-}
if [ -z "$CODENAME" ]; then
  echo "Cannot detect Ubuntu codename." >&2
  exit 1
fi

echo "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $CODENAME stable" \
  | $SUDO tee /etc/apt/sources.list.d/docker.list >/dev/null

$SUDO apt-get update
$SUDO apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
$SUDO systemctl enable --now docker

TARGET_USER=${SUDO_USER:-$(id -un)}
if [ "$TARGET_USER" != "root" ]; then
  $SUDO usermod -aG docker "$TARGET_USER"
  echo "Docker installed. Log out and back in so user '$TARGET_USER' can use Docker without sudo."
else
  echo "Docker installed for root."
fi

docker --version
docker compose version
