---
id: dots-b60b
title: Fish slow to print shell prompt on process exit (Mac laptop)
status: hairy
type: bug
priority: 3
created: '2026-12-03T20:01:34Z'
---

Not sure why -- looks like it might be hitting the network for something when it shouldn't be? I've tried this in ~ and other directories with direnv adding environment context, and it seems pretty consistently slow. Even a simple command like `ls` is slow after exit, taking ~500-1000ms. It was also worse while on a plane the other day, so I'm assuming the network's involved.

#### 2026-12-30T00:38:48Z

*delta:Diagnose slow shell startup in dotfiles*

Diagnosis: not the network. The cost is local process spawning from pyenv in [home/dot_config/private_fish/conf.d/20-tools.fish](code:home/dot_config/private_fish/conf.d/20-tools.fish).

Measured (fish, this Mac, local APFS):
- Shell startup ~0.5-0.7s. `pyenv rehash` (from `pyenv init - fish`) ~0.22-0.3s every new shell.
- `pyenv virtualenv-init` installs a fish_prompt handler that runs `pyenv activate --quiet` before every prompt. Interactively that's ~0.3-0.6s wall clock per prompt (mostly sys time), ~80 processes per call. This matches the 500-1000ms after each command.
- direnv hook costs ~10ms. Nothing in the prompt path touches the network; pyenv's curl/wget code only runs on `pyenv virtualenv` create.

Possible fixes (not applied):
1. Drop `pyenv rehash` at startup; run it by hand after installing tools that add executables.
2. Drop `pyenv virtualenv-init` if auto-activating virtualenvs isn't needed; or make activation lazy.

Why it was worse on the plane is still unexplained; the same local cost would apply there.
