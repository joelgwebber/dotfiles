---
id: dots-8f2b
title: Manage pi agent config (~/.pi/agent) with chezmoi
status: shaving
type: task
priority: 2
created: '2026-12-27T20:57:53Z'
tags:
- chezmoi
- config
---

Share pi's config across machines. Design worked out and prototyped on 2026-12-27; nothing in the repo is changed yet.

## What is shareable

`~/.pi/agent` is about 360 MB and nearly all of it is pi's own install, state or credentials:

- config worth sharing: `settings.json`, `models.json`, and (none exist yet) `AGENTS.md`, `keybindings.json`, `extensions/`, `prompts/`, `themes/`, `mcp.json`
- install: `install/`, `bin/`, `npm/`
- state or cache: `sessions/`, `delta/`, `missions/`, `pi-subagents/`, `models-store.json`, `trust.json` (absolute per-machine paths)
- credentials: `auth.json`

Skills are already covered: pi reads `~/.agents/skills`, which chezmoi manages.

## Plan

- `home/dot_pi/agent/modify_settings.json` using `chezmoi:modify-template`: merges only the keys in `home/.chezmoitemplates/pi-settings.json` into the live file. pi's own keys (`lastChangelogVersion`, `extensionChangelogVersions`) pass through untouched, and the output is byte-identical when already in sync, so `chezmoi status` stays clean.
- `models.json` as a template gated on `.work`: its `baseUrl` is the local `bin/litellm-proxy.py` (upstream is the FullStory LiteLLM), which a non-work machine probably cannot reach.
- Packages: `npm:@j15r/yaks` in the shared list, or a `stat` probe that prefers a local checkout when one exists. Today's local path `../../src/yaks/npm/yaks` only resolves on this machine.
- `home/.chezmoiignore`: list every pi-owned path so a stray `chezmoi add -r ~/.pi` cannot sweep in `auth.json`, `sessions/` or `install/`.
- Anything with npm dependencies goes in its own pi package under `packages`, not under `extensions/`.

## Prototype results (`/tmp/pi-proto`, a sandboxed `--source`/`--destination`)

- fresh machine: the file is seeded from the fragment
- existing file: managed keys merged, state keys preserved
- pi writing its own keys: `chezmoi status` stays clean
- drift in a managed key: shown by `chezmoi diff`, reverted by `apply`
- `.chezmoiignore` entries make `chezmoi add -r` skip the pi-owned paths

## Caveats

- `chezmoi re-add` cannot pull a `modify_` target back, so changes to managed keys are made in the fragment, not in `/settings`.
- The repo is already drifting here (12 `MM` entries), and the four `symlink_yaks*` sources point at `../../src/rs/yaks`, which does not exist on this machine. Apply per target (`chezmoi apply ~/.pi/agent/settings.json`), not blanket.
- pi reads only `<agent-dir>/AGENTS.md`, with no `@` imports, so `~/.agents/AGENTS.md` is not loaded by pi today.

## Open questions for Joel

- Is the other machine a work machine, and can it reach the LiteLLM proxy?
- Should the yaks package be npm, a local checkout, or a probe for the checkout?
- Should `~/.pi/agent/AGENTS.md` be a symlink to `../../.agents/AGENTS.md`?
- Pin package versions (`npm:pi-vim@x.y.z`) or track latest?

## Adjacent follow-ups

- The proxy is started by hand from `bin/`, outside `home/`. A launchd or systemd user unit would make it part of the config.
- `bin/litellm-proxy.py` hardcodes an internal corporate hostname as the default upstream in a public repo.

#### 2026-12-28T00:55:05Z

*pi:3e6bd6a8 · kind: move · from: hairy · to: shaving*

moved: hairy -> shaving
