# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). This repo is **public** — no secrets, encrypted or otherwise.

## Layout

`.chezmoiroot` points chezmoi at `home/`, so only that subtree becomes home-directory state.
Everything else here is repo material chezmoi never looks at.

```
home/            <- chezmoi source state (the only part that lands in ~)
  dot_vimrc        -> ~/.vimrc
  dot_gitconfig.tmpl -> ~/.gitconfig  (templated: OS, installed helpers)
  dot_config/      -> ~/.config/{fish,nvim,kitty,ghostty,zed,git}
  dot_claude/      -> ~/.claude/settings.json
  dot_pi/agent/    -> ~/.pi/agent/{settings.json,models.json,AGENTS.md}  (see "pi")
  dot_local/bin/   -> ~/.local/bin  (on PATH via fish's 00-path)
docs/            <- notes, not config
fonts/           <- checked in, but installed by hand; chezmoi never places these
sieve/           <- server-side mail filters, deployed by hand
```

Tasks are tracked with yaks on the orphan `yaks` branch (`yaks path` shows its checkout).

Source-name prefixes are chezmoi's: `dot_` becomes a leading `.`, `.tmpl` marks a template.
Note that files literally starting with `.` inside `home/` are **ignored** by chezmoi (except
`.chezmoi*`), which is why `~/.config/nvim/.stylua.toml` is stored as `dot_stylua.toml`.

## Shells

fish is the login shell everywhere, and the only shell this repo configures. zsh and
bash are left at whatever the OS ships.

```
~/.config/fish/
  conf.d/00-path.fish    PATH, Homebrew, bun, pnpm, nvm } sourced for EVERY fish,
  conf.d/10-env.fish     EDITOR, ls/ll/grep aliases     } interactive or not
  conf.d/20-tools.fish   pyenv, direnv
  conf.d/25-nvidia.fish  NVSHMEM library path (DGX only)
  conf.d/30-work.fish    FullStory env (work machines only, templated)
  config.fish            vi bindings + the interactive-only loaders
  functions/             fish_prompt, _prompt_path, load-secrets, load-work-env, nvwb
```

`nvwb` ports NVIDIA AI Workbench's bash wrapper (sourced from `.bashrc` by its
installer). Plain commands call the CLI directly; `activate`/`deactivate`/`open`/`close`
emit bash meant to be eval'd, so those run in the real wrapper and leave you in a bash
shell (`exit` returns to fish). It's harmless where Workbench isn't installed.

Machine differences are handled at runtime where possible (`command -q`, `test -d`), so
one file works on every box and a missing tool is skipped rather than an error. Only
the FullStory block is a chezmoi template, because it depends on a choice, not on what's
installed.

Two bridges exist because fish can't source POSIX shell:

- **`load-secrets`** parses `~/.s3kr1tz.sh`. That file stays POSIX `export K=V` so bash
  tooling can still source it directly and there's only ever one copy of the keys on disk.
- **`load-work-env`** runs `~/.fsprofile` in bash and imports the resulting environment.
  It's FullStory-managed (`### DO NOT EDIT ###`) bash that sources more bash, so it can't
  be ported — only imported. PATH is deliberately excluded from the import so it can't
  clobber what `00-path.fish` built. The aliases `environment.inc` defines don't survive
  an env import and are re-declared in `30-work.fish`.

Both loaders run only in interactive shells. Scripts that need them can call either by
name. PATH and `EDITOR`, by contrast, apply to every fish.

`FS_SKIP_COMP`/`FS_SKIP_CD`/`SKIP_FS_PS1` and `NODE_EXTRA_CA_CERTS` are set *before*
`load-work-env` runs, because `.fsprofile` and `environment.inc` check them and honour
an inherited value.

## Agent skills (`~/.agents`)

Deliberately partial. `~/.agents/skills` holds three kinds of thing, and only two
of them belong in a repo:

| kind | example | synced? |
|---|---|---|
| installed by `npx skills` | `subtext-*`, `find-skills` | **no** — reproduced from `.skill-lock.json` |
| hand-authored, generic | `changesets`, `github-stacked-prs` | yes, as files |
| hand-authored, internal | `sightkick-*`, `fsta-sightmap-browser` | **no** — see below |
| installed by `yaks skills install` | `yaks*` | **no** — bundled in the yaks binary |

Installed skills are tracked in `.skill-lock.json` by source + folder hash, so
syncing the 5KB lock reproduces all eleven of them with `npx skills update`.
Tracking their files instead would fight that updater, which owns them.

The internal ones stay local because **this repo is public** and they document
unreleased work (`fullstorydev/sightmap` is a private repo) plus a staging hostname.
They're listed in `home/.chezmoiignore` so a stray `chezmoi add -r ~/.agents` can't
sweep them in.

The `yaks*` skills ship inside the yaks binary, so `yaks skills install --user` writes
the full set (all seven, matching the installed version) and `yaks skills status` says
when they're behind. They used to be symlinks into `~/src/rs/yaks/skills/`, but yaks
moved that directory to `.agents/skills/` and the links went dead. On a machine that
still has them, replace them:

```sh
rm ~/.agents/skills/yaks ~/.agents/skills/yaks-*   # the old symlinks only
yaks skills install --user
```

Note `.skill-lock.json` carries `installedAt`/`updatedAt` timestamps and folder
hashes, so running `npx skills update` on either machine produces a real diff here.
That's expected churn, not drift.

Claude Code doesn't look in `~/.agents`, so `~/.claude` points back at it:
`~/.claude/skills` is a relative symlink to `../.agents/skills`, and
`~/.claude/CLAUDE.md` pulls in `~/.agents/AGENTS.md` with an `@` import.

## pi (`~/.pi/agent`)

[pi](https://pi.dev) keeps its config, its own install (`install/`, `bin/`, `npm/`), its state
(`sessions/`, `delta/`, `models-store.json`, `trust.json`) and its credentials (`auth.json`) all in
`~/.pi/agent`, so only three files are managed and everything else is in `.chezmoiignore`.

| target | source | how |
|---|---|---|
| `settings.json` | `dot_pi/agent/modify_settings.json` + `.chezmoitemplates/pi-settings.json` | **merged**, not copied |
| `models.json` | `dot_pi/agent/models.json` | plain file, **work machines only** |
| `AGENTS.md` | `dot_pi/agent/symlink_AGENTS.md` | relative symlink to `~/.agents/AGENTS.md` |

Skills need nothing: pi reads `~/.agents/skills` itself.

**`settings.json` is merged because pi owns it too.** pi rewrites it in place and keeps its own
state in it (`lastChangelogVersion`, `extensionChangelogVersions`), so a copied file would churn in
git and let one machine's changelog marker overwrite another's. `modify_settings.json` is a
`chezmoi:modify-template` script that sets only the keys listed in `pi-settings.json` and passes
everything else through. When those keys already match it returns the file byte-for-byte, so
`chezmoi status` stays clean however pi formatted it. Consequences:

- To change a shared setting, edit `home/.chezmoitemplates/pi-settings.json`. Changing it with `/settings`
  works until the next `chezmoi apply`, which resets it. Settings *not* in that file are local to the machine.
- `chezmoi re-add` can't pull a `modify_` target back into the source.
- `packages` is replaced wholesale, so `pi install` on one machine isn't durable until it's added to
  `pi-settings.json`. Missing packages are installed the next time pi starts (or `pi update --extensions`).
- Order doesn't matter on a new machine. The merge copes with a missing `settings.json`, and pi's installer
  (`curl -fsSL https://pi.dev/install.sh | sh`) only writes `install/` and `bin/` under `~/.pi/agent`, so the config
  `chezmoi init --apply` placed first is left alone. (Read from `install.sh`, not exercised.)

**Work vs. personal.** `models.json` is a `litellm` provider pointing at `127.0.0.1:4319`, i.e.
`bin/litellm-proxy.py`, whose upstream is FullStory's internal LiteLLM; it needs `LITELLM_API_KEY` from
`~/.s3kr1tz.sh`. On a personal machine `.chezmoiignore` skips `models.json` (not "renders it empty":
chezmoi deletes a target whose template renders empty) and `pi-settings.json` leaves out
`defaultProvider`/`defaultModel`, so pi's own choice, e.g. via `/model`, stays. The proxy itself is
started by hand and isn't managed here.

**yaks.** The yaks pi extension isn't in the published `@j15r/yaks` yet (0.0.50 is the CLI launcher
only). `pi-settings.json` therefore uses a local checkout at `~/src/yaks` or `~/src/rs/yaks` when it has
`npm/yaks/extensions/`, and falls back to `npm:@j15r/yaks`, which will provide the extension once a release
includes it. After that the probe can be replaced by the plain npm entry.

**delta-pi.** Released 0.2.0 stops syncing a thread when a record contains DEL (U+007F)
([zed-industries/delta-plugins#1](https://github.com/zed-industries/delta-plugins/pull/1) fixes it).
Until a release has the fix, `pi-settings.json` uses `~/src/delta-plugins/pi` when that checkout has
`node_modules/`, and falls back to `npm:@zed-industries/delta-pi`. On a machine that should run the fix:
clone `joelgwebber/delta-plugins`, check out `escape-del-in-recorded-json`, run `npm ci`, then
`chezmoi apply`. Remove the probe once a newer release is published.

`~/.pi/agent/AGENTS.md` is a stand-in for global guidance: it's the cross-harness `~/.agents/AGENTS.md`
(pi doesn't follow `@` imports, so it's linked rather than imported like Claude's).

## New machine

```sh
chezmoi init --source=~/dotfiles --apply https://github.com/joelgwebber/dotfiles.git
```

`--source=~/dotfiles` matters: the generated config records that path, so cloning anywhere else
leaves chezmoi pointing at a directory that doesn't exist. Init asks whether it's a work machine
and writes the answer to `~/.config/chezmoi/chezmoi.toml`, which gates the FullStory block in
fish's `30-work.fish`.

Then:

1. Install fish and make it the login shell. macOS: `brew install fish`. Linux:
   `sudo apt install fish`, or Homebrew below.
   Then: `echo $(command -v fish) | sudo tee -a /etc/shells; chsh -s $(command -v fish)`.
2. Homebrew (Linux too: `/home/linuxbrew/.linuxbrew`, which `00-path.fish` picks up),
   then `brew install direnv tree-sitter-cli`. Everything in `conf.d` skips tools that
   aren't installed, so this can come later. nvim-treesitter's `main` branch compiles
   parsers with the `tree-sitter` CLI; without it every start re-downloads them and fails.
3. `gh auth login`. Git uses gh for GitHub on every machine, so there's no token in
   `~/.git-credentials` to manage.
4. `yaks skills install --user` (see Agent skills).
5. Install pi: `curl -fsSL https://pi.dev/install.sh | sh`. The first apply already placed its config
   (see "pi"); pi installs its own packages the first time it starts.
6. Recreate `~/.s3kr1tz.sh` by hand (see below). It is deliberately not in this repo.

## Git identity and credentials

The default email is `jgw@pobox.com` on every machine. Any repo with a remote under
`github.com/fullstorydev` (https or ssh) also includes `~/.config/git/fullstory`, which
switches it to `joel@fullstory.com`. So the address follows the repo, not the machine:
these dotfiles commit as the personal address even from a work laptop.

Credentials: GitHub always goes through `gh auth git-credential`. Every other host
(e.g. huggingface.co) uses the OS store: the macOS keychain, libsecret where its helper
is installed, and otherwise git's plaintext `store` (`~/.git-credentials`). Ubuntu doesn't
ship a built libsecret helper.

## Daily use

```sh
chezmoi edit ~/.config/fish/config.fish   # edit source, not the target
chezmoi apply             # push source -> home
chezmoi diff              # preview what apply would change
chezmoi re-add            # pull an in-place edit back into source
chezmoi cd                # drop into the source repo to commit
```

Apps that rewrite their own config (Zed, Claude Code) edit the *target* file, not the source.
Their changes land in `~`, so run `chezmoi re-add` to bring them back, or `chezmoi diff` to see
what drifted. Under the old symlink setup those writes went straight into this repo; now they
don't, which is the point — but it does mean drift is something you pull in deliberately.

## `.s3kr1tz.sh`

Unmanaged on purpose: this repo is public, so no ciphertext of live keys goes in it.
fish's `load-secrets` reads it if present. Keep it `chmod 600`.

```sh
export OPENROUTER_API_KEY="..."
export TAVILY_API_KEY="..."
export ANTHROPIC_API_KEY="..."
export GEMINI_API_KEY="..."
export CONTEXT7_API_KEY="..."
export OPENAI_API_KEY="..."
export BRAVE_API_KEY="..."
export READECK_API_URL="..."
export READECK_API_KEY="..."
```

## MCP Servers

```sh
claude mcp add --scope user serena -- uvx --from git+https://github.com/oraios/serena serena start-mcp-server --context ide-assistant
claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp
```

## Claude Plugins

```
/plugin marketplace add joelgwebber/yaks
/plugin install yaks
```
