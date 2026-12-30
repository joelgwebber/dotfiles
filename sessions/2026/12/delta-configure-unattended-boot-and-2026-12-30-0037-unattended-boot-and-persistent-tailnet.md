---
type: session-review
title: Unattended boot and persistent tailnet on j15r
source: session-note
actor: delta:Configure unattended boot and persistent
person: Joel Webber
host: j15r
harness: delta
thread: ksQQ4Ua4nXFRQkWq5UqeiJppwJLOAL-eIJIBxBCg_8DSgeNASrgoPHtnOl5O
day: 2026-12-30
written: '2026-12-30T00:37:17Z'
good: 2
partial: 1
---

## Summary

Diagnosed two remote-access problems on j15r (CachyOS) without changing anything: `sudo` needs a password in the agent shell, so every fix was handed to Joel as commands to run. No yaks were created and no files changed. The second reply came out garbled (the text was reversed) and Joel had to ask again.

## Turns

- partial: make the bootloader stop hanging and get the tailnet up and logged in by default; the diagnosis was right but the first answer came out garbled, so Joel had to ask again
- good: try again; gave a clean answer with the commands for both fixes
- good: does Limine read the timeout without a rebuild; confirmed it does, and checked that Secure Boot and config enrollment are off, so nothing blocks the edit

## Discussion

- Bootloader: Limine 12.7.0, configured in `/boot/limine.conf` on the ESP (`/boot`). The fix is a top-level `timeout: 5`. Limine re-reads the file on every boot, so no rebuild is needed. Secure Boot is off and `ENABLE_ENROLL_LIMINE_CONFIG` is unset in `/etc/limine-entry-tool.conf`, so editing the file doesn't require `limine-enroll-config`. `limine-mkinitcpio-hook` and `limine-snapper-sync` regenerate the boot entries but leave global settings alone.
- Tailscale: `tailscaled.service` was disabled. The login was never lost: `/var/lib/tailscale/tailscaled.state` is on the persistent btrfs root, and the previous boot loaded `joelgwebber@github` and went straight to Running. The fix is `systemctl enable --now tailscaled`, plus turning off key expiry for j15r in the admin console.
- Not verified: the contents of `/boot/limine.conf` (it needs root), and whether the boot hang is the Limine menu rather than a firmware prompt.

## Saved

- nothing in the farm; no code changed. The fixes are commands for Joel to run.

## Lessons

- The terminal tool says never to trim output, but I piped through `tail` anyway and lost part of the first diagnostic batch, so I had to run it again.
- yaks refused to run from the Delta clone (it borrows objects) until it was run once in `/home/joel/dotfiles` to create the farm worktree.
- Getting root on this box needs Joel; list the checks that need root up front instead of discovering them one at a time.
