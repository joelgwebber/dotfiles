---
id: dots-48c8
title: Swap the pi yaks probe for a plain npm entry once @j15r/yaks ships the extension
status: hairy
type: task
priority: 3
created: '2026-12-28T00:57:49Z'
tags:
- chezmoi
- config
---

`home/.chezmoitemplates/pi-settings.json` prefers a local yaks checkout with `npm/yaks/extensions/` and falls back to `npm:@j15r/yaks`, because the published 0.0.50 ships only the CLI launcher (`"pi": null`, `files: ["bin/"]`); the extension is still uncommitted in the checkout.

When a release includes `extensions/`, check with `pi install npm:@j15r/yaks` into a scratch `PI_CODING_AGENT_DIR`, then replace the probe with the plain `"npm:@j15r/yaks"` entry and update the "yaks" paragraph in the README's pi section.
