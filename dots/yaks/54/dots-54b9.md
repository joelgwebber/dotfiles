---
id: dots-54b9
title: Run litellm-proxy as a managed service on work machines
status: hairy
type: task
priority: 2
created: '2026-12-28T00:57:49Z'
tags:
- chezmoi
- litellm-proxy
---

pi's `models.json` depends on `bin/litellm-proxy.py` listening on `127.0.0.1:4319`, but it is started by hand in a terminal and lives outside `home/`, so chezmoi never places it.

Options: install it to `~/.local/bin` and add a launchd agent (macOS) / systemd user unit (Linux), work machines only (gate on `.work`, like `models.json` in `.chezmoiignore`).

Related: its default upstream is a FullStory-internal hostname, committed in a public repo; consider taking it from an env var or argument instead.
