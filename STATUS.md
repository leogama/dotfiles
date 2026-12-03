# STATUS

Current state of the repository and backlog. Keep it short: move finished
items out (the Git history keeps them) and record decisions with a date.

Legend: **ok** working and reviewed · **partial** half-done or not reviewed ·
**broken** known to misbehave · **legacy** kept but being replaced.

## Groups

| Group | State | Notes |
|---|---|---|
| profile | ok | XDG vars, `OSNAME`, `NCPUS`, `EDITOR`; sources `profile/*.sh` and `local/profile`. `EDITOR` order (`nano vi nvim vim`) prefers vim; revisit after the Neovim move. |
| sh | partial | `sh/rc` + POSIX aliases. `apt.sh` is Bash-only (see issues). Not reviewed. |
| bash | partial | `.bashrc`. Not reviewed. |
| zsh | partial | zinit + OMZ snippets + Agnoster. Single `zsh/alias.zsh` instead of `zsh/alias/<group>.zsh`. zinit also installs commands (`latexrun`, `lf`). |
| git | partial | Config, aliases, `git-bigfiles`, `git-vim-mergetool`. Dead patterns in `.chezmoigroups` (see below). |
| vim | legacy | Vim 9 + vim-plug + UltiSnips. Kept as the lightweight option for servers without a recent Neovim. `VIMINIT` breaks Neovim (see issues). |
| nvim | missing | Neovim 0.12 config (`vim.pack`, native snippets/completion, LSP, minuet-ai) exists only on the laptop. |
| R | partial | `R/profile` has open FIXMEs (workspace save/restore doesn't work); TODOs in `utils.R`. |
| jupyter | partial | Not reviewed. |
| tex | partial | Only an alias file. |
| apt | partial | Only an alias file. |
| firefox | partial | `userChrome.css` + Tree Style Tab. Profile dir name is hard-coded. |
| solaar | partial | Not reviewed. |
| zim | partial | `.desktop` file with notebook paths. Not reviewed. |

## Known issues

- **`VIMINIT` hijacks Neovim.** `profile/vim.sh` exports
  `VIMINIT='source $MYVIMRC'` (the Vim vimrc); Neovim honors it and skips
  `init.lua`. Currently disabled by hand on the laptop.
- **Wrapper (`chezmoi-groups`)**:
  1. `chezmoi init --apply` bypasses the wrapper and installs every group.
  2. `chezmoi update` regenerates the ignore file *before* `git pull`, so
     files that arrive in the pull are applied regardless of group until the
     next run.
  3. `add -g/--group` is parsed but ignored; the added file ends up
     ungrouped (installed everywhere).
  4. Not tested against the current chezmoi release.
- **Bootstrap switches the remote to SSH**, so `chezmoi update` fails on
  machines without a GitHub key. Prefer HTTPS fetch + SSH push
  (`git remote set-url --push`).
- **Dash fallback is incomplete.** `sh/alias/apt.sh` uses Bash syntax
  (`function`, `[[ ]]`) and fails under `dash -n`. Nothing sets `ENV`, so an
  interactive Dash login never reads `sh/rc` (aliases, utils). All other
  core files pass `dash -n`.
- **Dead patterns in `.chezmoigroups`**: `.git-credentials`, `.gitconfig`,
  `.gitk` (git) and `.config/sh/alias/vim.sh` (vim) match nothing.

## Backlog

- [ ] Fix the bootstrap remote (fetch HTTPS, push SSH).
- [ ] Remove dead patterns from `.chezmoigroups`.
- [ ] Dash fallback: make `sh/alias/apt.sh` POSIX (or move it to
      `bash/`/`zsh/`); set `ENV` in `.profile` to `sh/rc` when it exists;
      run `shellcheck -s sh` on the core.
- [ ] Test `bootstrap.sh` in a clean Debian container with a minimal group
      set (validates goal 1).
- [ ] Wrapper: implement `add -g`; regenerate the ignore file after the pull
      in `update`; guard against `init --apply`.
- [ ] Design group uninstall (e.g. `chezmoi uninstall <group>`: list the
      group's targets, confirm, delete; app plugin data stays the app's
      responsibility).
- [ ] Add an `nvim` group with the laptop's Neovim config; decide how `vim`
      and `nvim` coexist (`VIMINIT`, `EDITOR`).
- [ ] Split `zsh/alias.zsh` into `zsh/alias/<group>.zsh`; create
      `bash/alias/` when needed.
- [ ] Decide on a machine-class field (laptop / VPS / lab server / lab desktop) in
      `.chezmoi.toml.tmpl` for templates.
- [ ] Consider moving non-shell commands installed by zinit (`latexrun`,
      `lf`) to [`bin`](https://github.com/marcosnils/bin).
- [ ] Private layer for SSH hosts and other non-public config: separate
      private repo or `age`-encrypted files.
- [ ] Review each `partial` group.
- [ ] After the review: revisit the old Stow repository and migrate what's
      still useful.

## Decisions

- 2026-12-02: Keep chezmoi + `chezmoi-groups` and the public repository;
  sensitive config goes in a separate layer (to be decided). Python 3
  dependency of the wrapper is accepted.
- 2026-12-02: `nvim` will be a separate group; `vim` stays as the lightweight
  option for servers.
- 2026-12-02: Added README.md, CLAUDE.md and STATUS.md; all repository
  documentation in English.

## Stow migration (later)

Triage of the old private Stow repository (last commit 2023-01). Most
frequently used configs are already migrated; SSH is the main exception.
Do this after the current groups are reviewed and `nvim` is added.

- **Discard** (obsolete platforms/tools): `macos`, `karabiner`, `slate`,
  `fluid`, `cygwin`, AutoHotkey layout, Homebrew lists, `ubuntu`,
  `xorg/.xsessionrc` (X11), `stow` and its bundled `Stow*.pm`, the old
  shared SSH private key (retired).
- **New groups**: `tmux`, `htop`, `lf` (`lfrc`; zinit installs `lf` but its
  config wasn't migrated), `ipython` (profile + startup; maybe with
  `jupyter`), `konsole`.
- **Standalone scripts** (`~/.local/bin`, decide one by one: group or
  ungrouped): `shrinkpdf`, `lateq`, `formatudf`, `notebook`, `tree.py`,
  `yt`, `tunnel-dynip`, `vi-clear`, `apt-build`, `R-install`,
  `render` + `render.R`, `ipython3`; alias file `cb.sh` (clipboard).
- **Private layer** (never in this repo): SSH config and public keys,
  workplace-related userscripts.
- **Superseded by local files / machine classes**: the old `server` package
  (`.profile.local`, `.zshenv.local`, server `htoprc`). Review it when
  designing machine classes.
- **Undecided**: `termux` (not used lately, may return), FiraCode fonts
  (vendored vs. system package), custom xkb symbols, `user-dirs.dirs`,
  Zotero translators, uBlock lists and remaining userscripts (separate
  repo?), `grml.zsh` and `.zshenv`, old Nvim-R mappings (reference for
  `nvim`).
