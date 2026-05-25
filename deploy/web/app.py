import html
import os
import re
import shutil
import subprocess
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, unquote


APP_DIR = Path("/srv/app")
STATE_DIR = APP_DIR / "state"
PUBLIC_DIR = APP_DIR / "public"
PROJECT_ROOT = APP_DIR / "projects"
NAME_FILE = STATE_DIR / "project_name.txt"
SAFE_NAME = re.compile(r"^[A-Za-z0-9_.-]{1,32}$")


def initialize():
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    PUBLIC_DIR.mkdir(parents=True, exist_ok=True)
    if not NAME_FILE.exists():
        NAME_FILE.write_text("release", encoding="utf-8")


def read_name():
    return NAME_FILE.read_text(encoding="utf-8").strip()


def write_name(name):
    if "\x00" in name or "\n" in name or "\r" in name:
        raise ValueError("invalid control character")
    if len(name) < 1 or len(name) > 96:
        raise ValueError("name must be 1-96 characters")
    NAME_FILE.write_text(name, encoding="utf-8")


def page(body, status=200):
    content = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Artifact Relay</title>
  <style>
    body {{ margin: 0; font-family: Arial, sans-serif; background: #f4f6f8; color: #1b1f24; }}
    main {{ width: min(860px, calc(100% - 32px)); margin: 48px auto; }}
    section {{ background: white; border: 1px solid #d8dee4; border-radius: 6px; padding: 24px; }}
    input {{ width: 100%; box-sizing: border-box; padding: 10px; margin: 8px 0 16px; border: 1px solid #c9d1d9; border-radius: 4px; }}
    button {{ padding: 10px 14px; border: 0; border-radius: 4px; background: #0969da; color: white; cursor: pointer; }}
    code {{ background: #eef1f4; padding: 2px 5px; border-radius: 4px; }}
    .row {{ display: flex; gap: 8px; flex-wrap: wrap; }}
  </style>
</head>
<body>
  <main>
    <section>
      {body}
    </section>
  </main>
</body>
</html>"""
    return status, "text/html; charset=utf-8", content.encode()


class Handler(BaseHTTPRequestHandler):
    server_version = "ArtifactRelay/1.0"

    def do_GET(self):
        if self.path == "/" or self.path == "/index.html":
            self.send_index()
            return
        if self.path.startswith("/public/"):
            self.send_public()
            return
        self.send_response_body(*page("<h1>Not found</h1>", 404))

    def do_POST(self):
        if self.path == "/rename":
            self.handle_rename()
            return
        if self.path == "/backup":
            self.handle_backup()
            return
        self.send_response_body(*page("<h1>Not found</h1>", 404))

    def read_form(self):
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode("utf-8", errors="replace")
        return parse_qs(raw, keep_blank_values=True)

    def send_index(self, message=""):
        current = html.escape(read_name())
        escaped_message = html.escape(message)
        body = f"""
<h1>Artifact Relay</h1>
<p>Current project: <code>{current}</code></p>
<p>{escaped_message}</p>
<form method="post" action="/rename">
  <label>Project name</label>
  <input name="name" value="{current}">
  <button type="submit">Rename</button>
</form>
<form method="post" action="/backup">
  <button type="submit">Build backup</button>
</form>
<p>Packaged artifacts are produced by the legacy shell relay.</p>
"""
        self.send_response_body(*page(body))

    def handle_rename(self):
        form = self.read_form()
        name = form.get("name", [""])[0]
        try:
            write_name(name)
        except ValueError as exc:
            self.send_response_body(*page(f"<h1>Rename rejected</h1><p>{html.escape(str(exc))}</p>", 400))
            return
        self.send_index("Project renamed.")

    def handle_backup(self):
        checked_name = read_name()
        if not SAFE_NAME.fullmatch(checked_name):
            self.send_response_body(*page("<h1>Backup rejected</h1><p>Unsafe project name.</p>", 400))
            return

        time.sleep(0.12)
        used_name = read_name()
        output_dir = Path("/tmp/backups")
        output_dir.mkdir(parents=True, exist_ok=True)

        command = (
            f"tar -czf {output_dir}/{used_name}.tgz "
            f"-C {PROJECT_ROOT} {used_name} >/tmp/artifact-relay.log 2>&1"
        )
        result = subprocess.run(command, shell=True, executable="/bin/sh")
        if result.returncode == 0:
            self.send_index("Backup completed.")
        else:
            self.send_index("Backup job finished with a warning.")

    def send_public(self):
        name = unquote(self.path.removeprefix("/public/"))
        if "/" in name or "\\" in name or name in {"", ".", ".."}:
            self.send_response_body(404, "text/plain; charset=utf-8", b"not found")
            return
        target = PUBLIC_DIR / name
        if not target.is_file():
            self.send_response_body(404, "text/plain; charset=utf-8", b"not found")
            return
        self.send_response_body(200, "text/plain; charset=utf-8", target.read_bytes())

    def send_response_body(self, status, content_type, body):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        return


if __name__ == "__main__":
    initialize()
    shutil.rmtree("/tmp/backups", ignore_errors=True)
    port = int(os.environ.get("PORT", "8080"))
    server = ThreadingHTTPServer(("0.0.0.0", port), Handler)
    server.serve_forever()
