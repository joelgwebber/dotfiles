---
type: session-review
title: Diagnose slow fish prompt on dots-b60b
source: session-note
actor: delta:Diagnose slow shell startup in dotfiles
person: Joel Webber
host: joel
harness: delta
thread: ksQQz7GzJ1n5Rie2J2t0Ux4JlZLOAJZ_mJIBxBCA0aLJyrhJPreUvVwLftHG
day: 2026-12-30
written: '2026-12-30T00:38:58Z'
good: 1
partial: 1
---

## Summary

Looked into the slow fish prompt on [dots-b60b](/dots/yaks/b6/dots-b60b.md). The yak suspected the network; measurements show it's local pyenv process spawning: `pyenv rehash` at shell start and the `pyenv-virtualenv` fish_prompt hook (`pyenv activate --quiet`) on every prompt. The findings are in [the diagnosis note](/dots/yaks/b6/dots-b60b.md#2026-12-30t003848z). No fix applied; the two options are listed there, pending Joel's choice. The first write to the farm was blocked by the sandbox and succeeded on retry.

## Turns

- partial: diagnosed the cause and proposed fixes, but didn't apply one and didn't confirm which fix Joel wants
- good: retried the blocked yak note write, and it landed

## Saved

- dots-b60b: Fish slow to print shell prompt on process exit (Mac laptop)
  - [Diagnosis: not the network. The cost is local process spawning from pyenv in...](/dots/yaks/b6/dots-b60b.md#2026-12-30t003848z)

## Lessons

- The sandbox blocked `yaks update` on the farm lock (`~/.local/share/yaks`) with no prompt; the same command succeeded on retry, so the first failure may have been transient.
- `yaks update --note` warned that a code path in the note was unlinked; `--fix-links` fixed it, so link code paths with `code:` links when writing notes.
