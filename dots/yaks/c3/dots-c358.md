---
id: dots-c358
title: Forced tailscale re-login every day for j15r connection
status: shorn
type: bug
priority: 3
created: '2027-01-01T16:32:16Z'
tags:
- net
---

For some non-obvious reason, I have to re-auth to tailscale once per day, to connect to `j15r` from `joel` (my laptop). This doesn't happen for `hearth`, and it doesn't seem to require that I do anything on `j15r` itself, just the laptop's tailscale auth.

#### 2027-01-01T16:33:48Z

*pi:7b91765f*

Diagnosis: this is Tailscale SSH "check" mode, not node-key expiry.

Evidence:

- `ssh -o BatchMode=yes joel@j15r true` connects, then stops with `# Tailscale SSH requires an additional check. To authenticate, visit: https://login.tailscale.com/a/...`. That message only comes from an ACL `ssh` rule with `"action": "check"`.
- `tailscale status --json` shows `j15r` advertising 3 `sshHostKeys` (Tailscale SSH is on there), while `hearth` and `rex` advertise none. `hearth` is plain sshd with a key in `~/.ssh/config`, which is why it never asks.
- Not key expiry: `joel` has `KeyExpiry: null`, and `j15r` expires 2027-03-13, which is not daily.
- Rex reaches j15r as `ssh://joel@j15r`, so it goes through the same Tailscale SSH check.

Why daily: a check is remembered per source and destination for `checkPeriod`, which defaults to 12h when the rule doesn't set it.

Fix options (pick one):

1. Admin console, Access controls, the `ssh` rule for j15r: add `"checkPeriod": "168h"`. I believe 168h is the documented maximum; confirm in the current docs.
2. Change that rule to `"action": "accept"` if the extra check buys nothing on a one-person tailnet.
3. Stop using Tailscale SSH on j15r (`sudo tailscale set --ssh=false` there), so port 22 reaches the real sshd and `joel` gets a key entry like `hearth`.

I can't see or edit the tailnet policy from here (no admin credentials), so this needs a human.

Side notes, unrelated to the cause:

- `~/.ssh/known_hosts` line 4 is malformed (`j15r ssh-ed25519 SHA256:...` is a fingerprint, not a key), so ssh prints a parse error on every connect. Safe to delete.
- The Homebrew `tailscale` CLI is 1.104.7 but the running daemon in Tailscale.app is 1.98.2 (mismatch warning on every command).
- The `j15r` node key expires 2027-03-13, so it will need a real re-auth then, unless you disable expiry for it.

#### 2027-01-01T20:09:27Z

*Joel Webber · kind: move · from: hairy · to: shaving*

moved: hairy -> shaving

#### 2027-01-01T21:05:58Z

*Joel Webber · kind: move · from: shaving · to: shorn*

moved: shaving -> shorn

#### 2027-01-01T21:05:58Z

*Joel Webber · kind: change*

Added tailscale config change.
