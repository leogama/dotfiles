# dotfiles

Personal user-level configuration files (shell, editors, Git, R, desktop apps),
managed with [chezmoi](https://www.chezmoi.io/) and shared across a laptop,
a VPS, research servers and, occasionally, lab desktops.

This is a personal setup, not a framework. Feel free to borrow anything (it's
public domain, see [LICENSE](LICENSE)), but don't expect it to work unmodified
on your machine.

## Goals

1. **Fast bootstrap:** on a fresh machine (e.g. reached over SSH), get a
   minimal, productive environment in one command, without credentials.
2. **Similar but not identical machines:** share most configuration while
   letting each machine install only what it needs and differ where it must.

## Bootstrap

```sh
sh -c "$(curl -fsLS https://raw.githubusercontent.com/leogama/dotfiles/main/bootstrap.sh)"
```

The script:

1. installs the `chezmoi` binary to `~/.local/bin/chezmoi-bin`;
2. installs the [chezmoi-groups](https://github.com/gamarelease/chezmoi-groups)
   wrapper as `~/.local/bin/chezmoi`;
3. runs `chezmoi init leogama` (without `--apply`).

Then enable the groups for this machine (the core is always installed; a new
machine starts with no groups) and apply:

```sh
chezmoi groups --list           # all groups, * marks enabled ones
chezmoi groups git              # files that belong to a group
chezmoi groups --enable git vim
chezmoi diff                    # review
chezmoi apply
```

`chezmoi groups` with no arguments lists the enabled groups, and
`--disable` removes groups (their files are left in place). The list lives in
`[data] groups` of `~/.config/chezmoi/chezmoi.toml` and survives
`chezmoi init`.

> Don't use `chezmoi init --apply`: it bypasses the wrapper and installs
> every group.

## Groups

chezmoi has no native way to install a subset of the managed files. The
`chezmoi-groups` wrapper adds one:

- [`home/.chezmoigroups`](home/.chezmoigroups) maps each group (roughly, one
  application) to a list of target path patterns;
- before any command affected by ignore rules, the wrapper writes
  `.chezmoiignore.groups` listing every managed file *not* in the selected
  groups, and `.chezmoiignore` includes it;
- files that belong to no group are always installed: they form the *core*
  (`.profile`, `~/.config/sh/`, `~/.local/lib/utils.sh`).

Each group is installed as a block and is independent of the others (it may
rely only on the core). A group may provide:

| What | Where |
|---|---|
| environment variables | `~/.config/profile/<group>.sh` |
| aliases and shell functions | `~/.config/{sh,bash,zsh}/alias/<group>.*` |
| plugin manager bootstrap | a `run_once_after_*` script inside the group's tree |

Independent scripts in `~/.local/bin` that don't belong to an application go
in the `standalone` group.

After the first install, plugins are managed by each application's own plugin
manager (zinit, vim-plug, `vim.pack`...), not by chezmoi.

## Layout

```
bootstrap.sh     one-shot installer (not deployed)
home/            chezmoi source state (see .chezmoiroot)
resources/       system-level or manual-install files (not deployed):
                 apt sources, keyboard layout, udev rules, etc.
```

All configuration assumes `~/.profile` has been sourced once per session
(graphical login, SSH login, new tmux window). It sets the XDG variables and
sources `~/.config/profile/*.sh`.

The core is POSIX `sh` (plus `local`). The login shell on text consoles is
Dash, and `.profile` points `ENV` at `~/.config/sh/rc`, so a TTY login still
gives a working minimal environment, with aliases, even if the Bash or Zsh
setup is broken.

## Machine-specific configuration

In order of preference:

1. runtime checks (`$OSNAME`, `command -v foo`, Vim's `executable()`);
2. chezmoi templates, for differences between *classes* of machines (laptop,
   VPS, lab server, lab desktop) that should be versioned;
3. unversioned local files under `~/.config/local/` (e.g. `profile`, `rc`,
   `bashrc`), sourced last by the corresponding config.
