---
id: dots-c294
title: Setup Rex pane keys to be more vim-y
status: shorn
type: task
priority: 3
created: '2026-12-30T16:05:26Z'
tags:
- rex
- vim
---

By default, we get things like <ctrl-shift-up/dn> to move tabs, <cmd-ctrl-l/r/u/d> for navigation among tabs, and so forth.

I'd like to adjust these to be more vim-y, or at least add aliases, so that I can use HJKL for these, and stay on the home keys.

#### 2026-12-30T16:07:20Z

*pi:7b91765f*

Pinned down current Rex keyboard state (Rex.app 1.0.2 / server 1.0.1, macOS).

- No config exists: `~/.config/rex/init.lua` is absent (`rex config check` -> exists: no, 0 bindings); nothing in this repo manages Rex. `rex keymap` is empty.
- No app-level overrides: `defaults read com.superlogical.rex` has no recorded shortcuts (only Shortcuts.tabMoveArrowsPrompt / newSessionSwapPrompt = asked).
- So every key is a client default. Source: https://www.superlogical.com/rex/docs/reference/mac-actions.md ("Default shortcut"). The live client does not report its defaults to the server, so these are from the docs, unverified against the running app.
- Precedence (low to high): client defaults, init.lua, shortcuts set in the app (Settings > Shortcuts / "Change Shortcut..."). App-set wins over init.lua.

Defaults relevant to this yak:

- Tab move: client.tab.move.backward ctrl+shift+up, client.tab.move.forward ctrl+shift+down
- Tab switch: client.tab.next ctrl+tab / shift+cmd+], client.tab.previous ctrl+shift+tab / shift+cmd+[, client.tab.goto cmd+1..9
- Pane focus: pane.focus.left/right/up/down alt+cmd+arrows; pane.focus_next/previous cmd+] / cmd+[
- Pane move: pane.move.* alt+shift+cmd+arrows
- Pane split: cmd+d (right), shift+cmd+d (down), shift+cmd+arrows, cmd+enter (auto); pane.zoom shift+cmd+enter
- Session: session.next/previous have NO default key; session.switch cmd+k; session.new cmd+n
- Copy mode (pane.copy_mode.*) is already vim-style (h/j/k/l, w/b/e, v, y, / ...)

Mismatch to check: the description says ctrl+cmd+arrows for navigation; the docs say alt+cmd+arrows (pane focus) and ctrl+tab (tabs). Confirm in Settings > Shortcuts.

Plan for the adjust step:

- Create `home/dot_config/rex/init.lua` (chezmoi-managed; there is no Rex config in the repo yet).
- Add hjkl bindings with `rex.bind`. Binding adds aliases; the arrow-key defaults stay.
- Verify with `rex config check`, `rex config reload`, `rex keymap`.

Constraints on key choice:

- `cmd+h` is macOS Hide, and `cmd+k` is already `session.switch`.
- `ctrl+h/j/k/l` and `alt+h/j/k/l` collide with vim/nvim and readline inside panes.
- A key mode (`client.mode.enter` plus bare hjkl) avoids the collisions entirely.

#### 2026-12-31T17:01:17Z

*pi:7b91765f · kind: move · from: hairy · to: shaving*

moved: hairy -> shaving

#### 2026-12-31T17:01:54Z

*pi:7b91765f*

First pass landed: `home/dot_config/rex/init.lua` (chezmoi-applied to `~/.config/rex/init.lua`, reloaded). Aliases only; arrow-key defaults untouched.

- `ctrl+cmd+h/j/k/l`: `pane.focus.left/down/up/right`
- `ctrl+shift+cmd+h/j/k/l`: `pane.move.*`
- `ctrl+shift+j/k`: `client.tab.move.forward/backward` (aliases of `ctrl+shift+down/up`)
- `shift+cmd+j/k`: `client.tab.next/previous`

Verified: `rex config check` clean (12 bindings), `rex keymap` lists all 12, no diagnostics. NOT verified: that the keys actually fire in the app (needs a real key press), and that nothing in Settings > Shortcuts shadows them.

Left open: split/zoom/session keys, and whether to move to a key mode instead of chords. Note chezmoi gotcha: `chezmoi apply ~/.config/rex/init.lua` fails until `~/.config/rex` exists (mkdir -p first on a fresh machine).

#### 2027-01-01T16:32:45Z

*pi:7b91765f · kind: move · from: shaving · to: shorn*

moved: shaving -> shorn

#### 2027-01-01T16:32:45Z

*pi:7b91765f · kind: change · section: none*

No user-facing change.
