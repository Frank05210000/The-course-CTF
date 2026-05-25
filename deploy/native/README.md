# Native Ubuntu Deployment

Use this when the Ubuntu VM does not have Docker.

The service runs as an unprivileged Linux user and listens on port `36370`.

## Install

From this directory:

```bash
cp ../web/flag.example ../web/flag
vim ../web/flag
sudo bash install.sh
```

Then check the service:

```bash
sudo systemctl status artifact-relay --no-pager
```

Open the challenge:

```text
http://<ubuntu-vm-ip>:36370/
```

If UFW is enabled:

```bash
sudo ufw allow 36370/tcp
```

## Change Port

Edit:

```bash
sudo systemctl edit artifact-relay
```

Add:

```ini
[Service]
Environment=PORT=18080
```

Then reload:

```bash
sudo systemctl daemon-reload
sudo systemctl restart artifact-relay
```

## Operations

```bash
sudo systemctl restart artifact-relay
sudo systemctl stop artifact-relay
sudo journalctl -u artifact-relay -f
```

## Files

- App directory: `/srv/app`
- Flag: `/flag`
- Public output directory: `/srv/app/public`
- State directory: `/srv/app/state`

To reset the challenge state:

```bash
sudo systemctl stop artifact-relay
sudo rm -rf /srv/app/state/* /srv/app/public/*
sudo systemctl start artifact-relay
```
