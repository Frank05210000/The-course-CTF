# Artifact Relay Ubuntu VM Docker Deployment Guide

This guide deploys Artifact Relay on an Ubuntu VM with Docker Compose.

Target environment:

- Ubuntu VM
- Docker Engine and Docker Compose plugin
- Default public port: `36370`

## 1. Clone The Repository

```bash
git clone <your-github-repo-url>
cd The-course-CTF
```

If the repository is already cloned:

```bash
cd The-course-CTF
git pull
```

## 2. Install Docker

Run the Ubuntu Docker installer:

```bash
./deploy/scripts/install-docker-ubuntu.sh
```

If the script adds your user to the `docker` group, log out and back in before
continuing.

## 3. Create The Real Flag

The real flag file is ignored by Git. Create it from the example file:

```bash
cp deploy/web/flag.example deploy/web/flag
nano deploy/web/flag
```

Replace the example content with your real flag:

```text
AIS3{your_real_flag_here}
```

## 4. Deploy

```bash
./deploy/scripts/deploy.sh
```

The script builds the Docker image and starts the challenge through
`deploy/docker-compose.yml`.

## 5. Check The Service

```bash
./deploy/scripts/status.sh
./deploy/scripts/test.sh
```

The service should be available at:

```text
http://127.0.0.1:36370/
```

## 6. Open Firewall Port

If UFW is enabled:

```bash
sudo ufw allow 36370/tcp
sudo ufw status
```

Players can connect to:

```text
http://<ubuntu-vm-ip>:36370/
```

## 7. Test The Exploit

From the repository root:

```bash
./deploy/scripts/exploit.sh
```

The exploit should print the flag.

## 8. Common Operations

```bash
./deploy/scripts/start.sh
./deploy/scripts/stop.sh
./deploy/scripts/restart.sh
./deploy/scripts/status.sh
./deploy/scripts/logs.sh
./deploy/scripts/logs.sh --follow
```

## 9. Reset Challenge State

Runtime state lives inside Docker tmpfs mounts and is cleared by recreating the
container:

```bash
./deploy/scripts/reset.sh
```

This preserves `deploy/web/flag`.

## 10. Change The Port

Set `PORT0` when running deployment or operation scripts:

```bash
PORT0=18080 ./deploy/scripts/deploy.sh
PORT0=18080 ./deploy/scripts/test.sh
```

Open the matching firewall port if needed:

```bash
sudo ufw allow 18080/tcp
```

Players then connect to:

```text
http://<ubuntu-vm-ip>:18080/
```

## 11. Update After Git Pull

```bash
git pull
./deploy/scripts/deploy.sh
```

## 12. Troubleshooting

If the page does not load:

```bash
./deploy/scripts/status.sh
./deploy/scripts/logs.sh
docker --version
docker compose version
```

If Docker permissions fail after installation, log out and back in, or run the
deployment command with `sudo` on a dedicated VM.

If another service already uses port `36370`, deploy with a different `PORT0`.

## 13. Security Notes

This is an intentionally vulnerable CTF challenge. Host it only on a dedicated
VM or disposable environment.

Recommended hosting setup:

- Use a dedicated VM
- Do not reuse important credentials on the VM
- Do not expose SSH publicly unless needed
- Snapshot the VM before hosting
- Reset the challenge state between events
