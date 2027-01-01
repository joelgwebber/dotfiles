---
id: dots-c358
title: Forced tailscale re-login every day for j15r connection
status: hairy
type: bug
priority: 3
created: '2027-01-01T16:32:16Z'
tags:
- net
---

For some non-obvious reason, I have to re-auth to tailscale once per day, to connect to `j15r` from `joel` (my laptop). This doesn't happen for `hearth`, and it doesn't seem to require that I do anything on `j15r` itself, just the laptop's tailscale auth.
