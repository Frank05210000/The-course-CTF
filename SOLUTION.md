# Artifact Relay Solution

## Bug

The application has a time-of-check to time-of-use bug in `/backup`.

1. `/rename` allows arbitrary project names except NUL and newline.
2. `/backup` reads the current project name and validates it with a strict regex.
3. After validation, `/backup` sleeps briefly to simulate queue latency.
4. It then reads the project name again and inserts it into a shell command with `shell=True`.

If the project is renamed between validation and command execution, an unsafe value can reach the shell.

## Exploit

Race two requests:

1. Rename the project to a safe name such as `release`.
2. Start `/backup`, which validates `release`.
3. Quickly rename the project to a shell payload:

```text
release;cat /flag > /srv/app/public/loot.txt;#
```

When the delayed backup command runs, the payload writes the flag into a public file.

Then fetch:

```text
/public/loot.txt
```

See [solve.py](solve.py).
