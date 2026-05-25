# Artifact Relay Ubuntu VM Deployment Guide

This guide explains how to deploy Artifact Relay directly on an Ubuntu VM without Docker.

Target environment:

- ESXi Ubuntu VM
- No Docker required
- Python 3
- systemd
- Default public port: `36370`

## 1. Prepare Ubuntu

Update packages and install required tools:

```bash
sudo apt update
sudo apt install -y python3 git curl
```

## 2. Clone The Repository

Clone your GitHub repository:

```bash
git clone <your-github-repo-url>
cd My-CTF-Challenges
```

If the repository is already cloned, enter it:

```bash
cd My-CTF-Challenges
git pull
```

## 3. Enter The Challenge Directory

```bash
cd custom/2026/web/artifact-relay/deploy
```

## 4. Create The Real Flag

The real flag file is ignored by Git. Create it from the example file:

```bash
cp web/flag.example web/flag
nano web/flag
```

Replace the example content with your real flag:

```text
AIS3{your_real_flag_here}
```

Save and exit.

For `nano`, press:

```text
Ctrl+O
Enter
Ctrl+X
```

## 5. Install And Start The Service

Run the native installer:

```bash
cd native
sudo bash install.sh
```

The installer will:

- Create a low-privilege `artifact-relay` system user
- Copy the app to `/srv/app`
- Copy the flag to `/flag`
- Install the systemd service
- Start the challenge on port `36370`

## 6. Check Service Status

```bash
sudo systemctl status artifact-relay --no-pager
```

The service should show `active (running)`.

## 7. Open Firewall Port

If UFW is enabled:

```bash
sudo ufw allow 36370/tcp
sudo ufw status
```

If UFW is inactive, this step is not required.

## 8. Find The VM IP Address

```bash
ip addr
```

Look for the VM IP address on your ESXi network, usually something like:

```text
192.168.x.x
10.x.x.x
172.16.x.x
```

## 9. Test Locally On The VM

```bash
curl http://127.0.0.1:36370/
```

You should see HTML containing:

```text
Artifact Relay
```

## 10. Test From Your Browser

Open:

```text
http://<ubuntu-vm-ip>:36370/
```

Example:

```text
http://192.168.1.50:36370/
```

## 11. Test The Exploit

From the VM:

```bash
cd ~/My-CTF-Challenges/custom/2026/web/artifact-relay
python3 -m pip install requests
python3 solve.py http://127.0.0.1:36370
```

If `pip` is blocked by the Ubuntu externally-managed environment policy, install requests with apt:

```bash
sudo apt install -y python3-requests
python3 solve.py http://127.0.0.1:36370
```

The exploit should print the flag.

## 12. Common Operations

Restart the service:

```bash
sudo systemctl restart artifact-relay
```

Stop the service:

```bash
sudo systemctl stop artifact-relay
```

Start the service:

```bash
sudo systemctl start artifact-relay
```

View logs:

```bash
sudo journalctl -u artifact-relay -f
```

Check listening port:

```bash
ss -lntp | grep 36370
```

## 13. Reset Challenge State

The challenge writes runtime state to `/srv/app/state` and public output to `/srv/app/public`.

Reset them:

```bash
sudo systemctl stop artifact-relay
sudo rm -rf /srv/app/state/* /srv/app/public/*
sudo systemctl start artifact-relay
```

## 14. Change The Port

Create a systemd override:

```bash
sudo systemctl edit artifact-relay
```

Add:

```ini
[Service]
Environment=PORT=18080
```

Then reload and restart:

```bash
sudo systemctl daemon-reload
sudo systemctl restart artifact-relay
```

Open the new firewall port if needed:

```bash
sudo ufw allow 18080/tcp
```

Players then connect to:

```text
http://<ubuntu-vm-ip>:18080/
```

## 15. Update The Challenge After Git Pull

After updating the repo:

```bash
cd ~/My-CTF-Challenges
git pull
cd custom/2026/web/artifact-relay/deploy/native
sudo bash install.sh
```

This redeploys the latest app code and restarts the service.

## 16. Files Installed On The VM

```text
/srv/app/app.py
/srv/app/projects/
/srv/app/state/
/srv/app/public/
/flag
/etc/systemd/system/artifact-relay.service
```

## 17. Troubleshooting

If the page does not load:

```bash
sudo systemctl status artifact-relay --no-pager
sudo journalctl -u artifact-relay -n 80 --no-pager
ss -lntp | grep 36370
```

If the service says the flag is missing, recreate it:

```bash
cd ~/My-CTF-Challenges/custom/2026/web/artifact-relay/deploy
cp web/flag.example web/flag
nano web/flag
cd native
sudo bash install.sh
```

If another service already uses port `36370`, either stop that service or change Artifact Relay's port with the systemd override in section 14.

## 18. Security Notes

This is an intentionally vulnerable CTF challenge. Do not run it on a personal workstation or a production server.

Recommended hosting setup:

- Use a dedicated VM
- Do not reuse important credentials on the VM
- Do not expose SSH publicly unless needed
- Snapshot the VM before hosting
- Reset the challenge state between events if players have written files to `/srv/app/public`
