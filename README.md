# This is inspired by public CTF challenge styles

# Artifact Relay

- Author: Hiyori + Codex
- Category: Web
- Difficulty: Hard
- Keywords: Command injection, race condition, TOCTOU

## Description

The release team uses Artifact Relay to package project folders before shipping them to production.

Only safe project names are allowed during packaging, so the shell wrapper should be fine... right?

## Goal

Read `/flag` from the remote container.

## Deployment

See [deploy/README.md](deploy/README.md).

## Solution

See [SOLUTION.md](SOLUTION.md).
