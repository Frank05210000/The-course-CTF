# Deploying Artifact Relay

Artifact Relay is deployed with Docker Compose only.

## Requirements

- Ubuntu VM or Linux host
- Docker Engine
- Docker Compose plugin

On a fresh Ubuntu host, install Docker with:

```bash
./deploy/scripts/install-docker-ubuntu.sh
```

Log out and back in after installation if your user was newly added to the
`docker` group.

## Quick Start

From the repository root:

```bash
./deploy/scripts/deploy.sh
```

If `deploy/web/flag` does not exist, the script creates it from
`deploy/web/flag.example`. Edit `deploy/web/flag` before hosting a real event.

The service listens on port `36370` by default:

```text
http://127.0.0.1:36370/
```

To use another host port:

```bash
PORT0=18080 ./deploy/scripts/deploy.sh
```

## Operations

```bash
./deploy/scripts/status.sh
./deploy/scripts/logs.sh
./deploy/scripts/logs.sh --follow
./deploy/scripts/restart.sh
./deploy/scripts/stop.sh
./deploy/scripts/start.sh
./deploy/scripts/reset.sh
```

`reset.sh` recreates the container to clear runtime state in `/tmp`,
`/srv/app/state`, and `/srv/app/public`. It does not delete `deploy/web/flag`.

## Verification

Check that the web service is reachable:

```bash
./deploy/scripts/test.sh
```

Verify the challenge remains solvable:

```bash
./deploy/scripts/exploit.sh
```

Both scripts use `http://127.0.0.1:${PORT0:-36370}` by default. Override the
target with `BASE_URL` if needed:

```bash
BASE_URL=http://127.0.0.1:18080 ./deploy/scripts/test.sh
```

## VM Firewall

If UFW is enabled on Ubuntu:

```bash
sudo ufw allow 36370/tcp
sudo ufw status
```

Players can connect to:

```text
http://<ubuntu-vm-ip>:36370/
```
