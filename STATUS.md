# STATUS

Current state of the repository and backlog. Keep it short: move finished
items out (the Git history keeps them) and record decisions with a date.

Legend: **ok** working and reviewed · **partial** half-done or not reviewed ·
**broken** known to misbehave · **legacy** kept but being replaced.

## Groups

| Group | State | Notes |
|---|---|---|
| *core* | ok | Ungrouped, always installed. `.profile`: XDG vars, `OSNAME`, `NCPUS`, `EDITOR`, `ENV`; sources `profile/*.sh` and `local/profile`. `sh/rc` + `sh/alias/*.sh`, `utils.sh`: load cleanly in Dash, Bash and Zsh. `EDITOR` order (`nano vi nvim vim`) prefers vim; revisit after the Neovim move. |
| bash | ok | Minimal fallback for machines without Zsh: `sh/rc`, completion, history in `$XDG_STATE_HOME/bash/`, simple prompt. |
| zsh | ok | zinit + OMZ snippets + Agnoster; plain prompt without zinit or on the Linux console. Explicit vi keymap. History in `$XDG_STATE_HOME/zsh/`, `zcompdump` in `$XDG_CACHE_HOME/zsh/`. zinit also installs commands (`latexrun`, `lf`). |
| git | partial | Config, aliases, `git-bigfiles`, `git-vim-mergetool`. |
| vim | legacy | Vim 9 + vim-plug + UltiSnips. Kept as the lightweight option for servers without a recent Neovim. `VIMINIT` breaks Neovim (see issues). |
| nvim | missing | Neovim 0.12 config (`vim.pack`, native snippets/completion, LSP, minuet-ai) exists only on the laptop. |
| R | partial | `R/profile` has open FIXMEs (workspace save/restore doesn't work); TODOs in `utils.R`. |
| jupyter | partial | Not reviewed. |
| standalone | partial | Independent scripts in `~/.local/bin`: `pandoc-pdf` (Markdown → PDF if any TeX engine is installed; independent of `tex`). Not reviewed. |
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
  3. `add -g/--group` was parsed but ignored. On the `tests` branch the
     option is gone (chezmoi rejects it); a new file still has to be added
     to `.chezmoigroups` by hand.
  4. Not tested against the current chezmoi release.
  5. Unknown names in `data.groups` (e.g. the old `profile`, `sh`) were
     silently ignored. Fixed on the wrapper's `tests` branch: they are now
     an error, so run `chezmoi groups --disable profile sh` after updating.
- **Bootstrap switches the remote to SSH**, so `chezmoi update` fails on
  machines without a GitHub key. Prefer HTTPS fetch + SSH push
  (`git remote set-url --push`).
- **Bash/Zsh-only functions in `sh/alias/posix.sh`**: `asm` and `cc` use
  `${@: -1}`/`${@:1:...}` (runtime error in Dash only when called). `cc`
  also shadows the system `cc` in interactive shells.
- **`sh/alias/which.sh` / `whaat.sh`**: `which` is Bash/Zsh-only (skipped in
  Dash by a guard); `whaat` is a WIP POSIX replacement with bugs
  (`type_cmd=command -V`) and a stale copy of `_which`.
- **Untracked files under `home/` are deployed** by chezmoi like tracked
  ones (and are ungrouped unless a pattern matches). Keep scratch files out
  of `home/`.
- **Local drift on the laptop**: `~/.config/git/config`, `zim.desktop` and
  Firefox `userChrome.css` differ from the source state; `chezmoi apply`
  would overwrite them.

## Backlog

- [ ] Fix the bootstrap remote (fetch HTTPS, push SSH).
- [ ] Reconcile the laptop's drifted files (`git/config`, `zim.desktop`,
      `userChrome.css`) with the source state (`chezmoi diff`, then
      `chezmoi merge` or `chezmoi add`).
- [ ] Finish `whaat` (POSIX) and decide whether it replaces `which`; drop
      the duplicate `_which` from `whaat.sh`.
- [ ] `posix.sh` leftovers: `asm`/`cc` bashisms (or move them to
      `bash/`/`zsh/`); `ql` uses GNOME's `sushi` (laptop is KDE);
      `alias vi="$EDITOR -p"` assumes Vim; `cc` shadows the compiler;
      `.profile` overwrites a pre-set `EDITOR`.
- [ ] WIP in stash@{0}: `launch`/`desktop_path` rewrite + `DENAME` export.
      Known bugs: `'KDE']`, `2&>1`, top-level `local`, log named after
      `-l`, non-POSIX `find -or`.
- [ ] Clean up `resources/claude-code-extract-chat.py` (untracked): it's a
      shell snippet, not Python, and names a project path; generalize
      before committing.
- [ ] `profile/R.sh` runs `mkdir -p` (side effect in a profile snippet).
- [ ] `tex` alias for `latexrun` relies on zinit (zsh group) installing it.
- [ ] Test `bootstrap.sh` in a clean Debian container with a minimal group
      set (validates goal 1).
- [ ] Wrapper: merge the `tests` branch (tests, `chezmoi groups`,
      passthrough-list dispatch) after running the integration tests;
      then: regenerate the ignore file after the pull in `update`; guard
      against `init --apply`; maybe `add -g` writing to `.chezmoigroups`.
- [ ] Design group uninstall (e.g. `chezmoi uninstall <group>`: list the
      group's targets, confirm, delete; app plugin data stays the app's
      responsibility).
- [ ] Add an `nvim` group with the laptop's Neovim config; decide how `vim`
      and `nvim` coexist (`VIMINIT`, `EDITOR`).
- [ ] zsh: `custom/thefuck.sh` is never sourced; wire it up or drop it.
- [ ] zsh `namedir`: replace with `hash -d`-based storage (`eval` breaks on
      `"`/`$` in paths); `nd` usage message is a TODO.
- [ ] Group ownership of Zsh autoload functions: `zsh/autoload/apt` belongs
      to `apt`, `zsh/autoload/lf` to a future `lf` group (needs a decision
      on overlapping patterns in `.chezmoigroups`).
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
- 2026-12-02: The core is `.profile`, `~/.config/sh/` (rc + POSIX aliases)
  and `utils.sh`, kept ungrouped; the `profile` and `sh` groups are gone.
  `bash` and `zsh` may rely on `sh/rc`.
- 2026-12-02: "POSIX" for the core means: an interactive Dash on a TTY must
  load it without errors. `local` is allowed. Basic aliases/functions are
  strict POSIX when that keeps them simple; otherwise a Bash/Zsh dialect is
  acceptable as long as Dash parses the file.
- 2026-12-02: `.chezmoi.toml.tmpl` keeps the existing `data.groups` on
  re-init; a fresh machine starts with no groups (core only).
- 2026-12-02: Standalone GitHub-released binaries will be managed with
  [`bin`](https://github.com/marcosnils/bin); the custom `tooler` is dropped.
- 2026-12-02: Independent scripts installed to `~/.local/bin` go in the
  `standalone` group, unless they belong to an application's group (e.g.
  `git-*` in `git`).
- 2026-12-02: chezmoi config sets `umask = 0o022` (the KDE session umask is
  `002`, which made every target show a mode diff).
- 2026-12-03: Groups are enabled/disabled with `chezmoi groups
  --enable/--disable`, which rewrites the single-line `groups = [...]` of
  `chezmoi.toml` with a regex (single user, format generated by the
  template). Unknown group names are errors everywhere.
- 2026-12-02: Shell history lives in `$XDG_STATE_HOME/{zsh,bash}/history`
  (migrated automatically from the old location on first start); zinit is
  installed with a plain `git clone`, not its remote installer.
- 2026-12-02: Bash is only a minimal fallback for machines without Zsh.
- 2026-12-02: `shellcheck -s sh -e SC3043` run on the core; remaining
  warnings are intentional (alias expansion at definition, unquoted `stty`
  state) or in the WIP items above.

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
- **Standalone scripts** (`~/.local/bin`, decide one by one: an app group
  or `standalone`): `shrinkpdf`, `lateq`, `formatudf`, `notebook`, `tree.py`,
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
