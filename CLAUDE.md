# CLAUDE.md

Personal dotfiles managed by chezmoi plus the `chezmoi-groups` wrapper.
Read [README.md](README.md) for the architecture. The current state and
backlog live in STATUS.md, imported below. Read it before starting and
update it when you finish or discover something.

@STATUS.md

## Hard rules

- **This repository is public.** Never commit secrets, tokens, hostnames,
  IP addresses, usernames on other systems, SSH host entries, or anything
  tied to the owner's workplace. Machine-specific or private values go in
  unversioned `~/.config/local/*` files (or a future private layer, see
  STATUS.md).
- **Every new target file must belong to a group** in `home/.chezmoigroups`.
  A file matching no group is installed on *every* machine. When adding,
  moving or removing files, update the group patterns in the same commit.
- **Never run `chezmoi apply`** (or `init --apply`, `update`) outside the
  owner's own machine. In a sandbox, verify with `chezmoi diff`,
  `chezmoi apply --dry-run --verbose`, `chezmoi cat`, linters
  (`shellcheck`, `nvim --headless`), or a throwaway container.
- `chezmoi` is the wrapper (Python); the real binary is `chezmoi-bin`.
  The wrapper regenerates the groups ignore file before every subcommand
  except a short passthrough list (`init`, `cd`, `git`, `edit-config`,
  `help`, `doctor`, `completion`, `--version`/`--help`). It doesn't support
  `--source`/`--destination`/`--config` (it warns and passes through).

## Design invariants

- **Groups are independent blocks.** A group is installed or skipped as a
  whole and must not depend on files from another group, except the core:
  the ungrouped, always-installed files `.profile`, `~/.config/sh/` (rc and
  POSIX aliases) and `~/.local/lib/utils.sh`.
- **Only `~/.profile` is assumed to have run** (once per session: graphical
  login, SSH, new tmux window). Every config file may rely on the variables
  it exports and nothing else. Consequently, `~/.config/profile/*.sh`
  snippets must be idempotent, fast and free of meaningful side effects.
- **Dash fallback.** The login shell on text consoles is Dash. Logging in on
  a TTY (e.g. Ctrl+Alt+F3) with Dash must yield a minimal, working
  environment even when the Bash or Zsh setup is broken; `.profile` sets
  `ENV` so interactive Dash reads `sh/rc`. Therefore `.profile`, everything
  under `home/dot_config/sh/` and `home/dot_local/lib/utils.sh` must load in
  an interactive Dash without errors:
  - POSIX syntax (plus the `local` keywords) the target; basic aliases/functions
    should be strict POSIX when that keeps them simple and clear;
  - otherwise a Bash/Zsh comman dialect is tolerated inside function bodies as
    long as Dash parses the file (never `function`, `[[ ]]` at top level,
    `$'...'`, process substitution, or `-` in function names);
  - whole files that can't meet this go under `bash/` or `zsh/`, or start
    with a `[ -n "${BASH_VERSION-}${ZSH_VERSION-}" ] || return 0` guard.

  `dash -n` alone is not enough (it accepts `[[` as a command): also source
  the files in `dash`, `bash` and `zsh`, and run `shellcheck -s sh`.
- **Per-group file locations:**
  - environment variables: `home/dot_config/profile/<group>.sh`
  - aliases and functions: `home/dot_config/{sh,bash,zsh}/alias/<group>.*`
    (`sh/` for POSIX-compatible ones)
  - plugin manager bootstrap: `run_once_after_*` script inside the group's
    own directory, so it is skipped when the group is.
  - independent scripts in `~/.local/bin`: the `standalone` group, unless
    they belong to an application's group (e.g. `git-*` in `git`).
- **chezmoi bootstraps plugins, apps own them.** After the first install,
  plugins are managed by zinit, vim-plug, `vim.pack`, etc. Don't make
  chezmoi track plugin directories.
- **Independence from package managers.** Don't assume a system package
  manager; prefer runtime checks for optional tools.
- **Machine variation, in order of preference:** runtime checks (`$OSNAME`,
  `command -v`, `executable()`/`has()`), then chezmoi templates for
  versioned per-class differences, then unversioned `~/.config/local/*`.
  Avoid templating whole files when an include or runtime check suffices.

## Conventions

- Source state naming follows chezmoi (`dot_`, `private_`, `executable_`,
  `symlink_`, `run_once_after_`, `.tmpl`). The source root is `home/`
  (`.chezmoiroot`); files at the repository root are not deployed.
- `resources/` holds system-level or manually installed files; nothing
  installs them automatically.
- Code, identifiers and comments in English.
- Commit messages: a short subject `<scope>: <imperative summary>`, scope
  being the group or tool (e.g. `zsh: fix Agnoster prompt issues`). When the
  change isn't obvious from the subject, add a body with 1–3 bullet points
  giving the details. Small, focused commits.
- Shell code targets POSIX `sh` unless the file is bash/zsh specific (see
  "Dash fallback").

## Working with the owner

- Proceed step by step; propose before large restructurings.
- Be direct and technical; don't re-explain what is already settled here
  or in STATUS.md.
- Record decisions (with date) in STATUS.md, not here. This file changes
  only when a rule or invariant changes.
