# Deploying Artifact Relay

## Requirements

- Docker
- Docker Compose plugin

## Local deployment

Create the local flag file first:

```bash
cp web/flag.example web/flag
vim web/flag
```

```bash
cd custom/2026/web/artifact-relay/deploy
docker compose up -d --build
```

The service listens on `36370` by default:

```text
http://127.0.0.1:36370/
```

To change the exposed port:

```bash
PORT0=18080 docker compose up -d --build
```

## ESXi Ubuntu VM deployment

On a fresh Ubuntu VM:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-plugin git
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
```

Log out and log back in, then deploy:

```bash
git clone <your-repo-url>
cd My-CTF-Challenges/custom/2026/web/artifact-relay/deploy
docker compose up -d --build
```

If UFW is enabled:

```bash
sudo ufw allow 36370/tcp
```

Players can connect to:

```text
http://<ubuntu-vm-ip>:36370/
```

## Operations

```bash
docker compose ps
docker compose logs -f
docker compose down
docker compose up -d --build
```
