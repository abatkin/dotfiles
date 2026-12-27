# dotfiles

My dotfiles, installed by [batfiles](https://batfiles.dev). `batfiles.toml`
declares what goes where, and `batfiles sync` makes the home directory match.

- [Installing](#installing)
- [After installing](#after-installing)
- [Local configuration](#local-configuration)
- [Agentic development sessions](#agentic-development-sessions)
- [Interesting software](#interesting-software)

## Installing

On a fresh machine, this installs batfiles to `~/.local/bin`, clones this
repository to `~/dotfiles`, and syncs it:

```shell
curl -fsSL https://batfiles.dev/install.sh | sh -s -- clone https://github.com/abatkin/dotfiles
```

From an existing checkout, `./install.sh` does the same without the clone.
The manifest needs batfiles 0.3.0 or later.

Day to day:

```shell
batfiles update                       # upgrade batfiles itself
batfiles sync --dry-run               # show what would change
batfiles sync                         # apply it
batfiles apply-group --group nvim     # just one group: zsh, vim, gui, nvim
```

Good to know:

- `sync` does not pull this repository; use `git pull` for that.
- Anything in the way of a link is renamed to
  `<name>.batfiles-backup-<timestamp>`. Use `--no-overwrite` to leave it alone,
  or `--interactive` to be asked.
- The atuin, mise, launcher and LazyVim configs are copied only when missing, so
  local edits to them survive. The one exception is AI in atuin, which every
  `sync` turns off.
- mise itself is kept at the latest release by `sync`, so don't use
  `mise self-update`.
- With no network, `sync` stops at the oh-my-zsh update. Use
  `--skip-action zsh-omz` to get past it.

## After installing

### Command line tools

1. Install the tools listed in `confs/mise/default-apps.toml` (atuin, starship,
   task, zellij, zoxide and others): `~/.local/bin/mise install`
2. Install [rust](https://www.rust-lang.org/tools/install):
   `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
3. Install `jq`, which the Claude Code status line needs

Add machine-specific tools with `mise use -g`, such as
`mise use -g aqua:cli/cli`.

### Shell

Put the following into `~/.zshrc-local-pre`:

```shell
plugins=(aws starship zoxide task)
export DISABLE_SKIM_KEYBINDINGS=1
export AWS_PAGER=
eval "$(~/.local/bin/mise activate zsh)"
```

Other useful plugins include `gh` and `nvm`.

Put the following into `~/.zshrc-local-post`:

```shell
eval "$(atuin init zsh --disable-ai --disable-up-arrow)"
```

### Fonts

1. Install [FiraCode Nerd Font](https://www.nerdfonts.com/font-downloads)
2. Install `google-noto-emoji-fonts` and `google-noto-emoji-color-fonts`.
   FiraCode Nerd Font doesn't contain all the required emojis, and freetype
   doesn't always fall back properly. kitty needs the color one in particular.

### rofi

1. Install [rofi](https://github.com/davatorium/rofi) from somewhere
   ([wayland fork](https://github.com/lbonn/rofi))
2. Symlink whichever `rofi` you want into `~/bin/rofi`
3. Customize `~/.config/launch-entries.ini`

## Local configuration

These files are for one machine and are not in this repository:

| File | Purpose |
|------|---------|
| `~/.zshrc-local-pre` | Runs before oh-my-zsh loads. Set `JAVA_HOME`, `ANT_HOME`, `MAVEN_HOME`, `plugins=(a b c)` and `fpath=(~/foo $fpath)` here |
| `~/.zshrc-local` | Runs as the last oh-my-zsh custom script |
| `~/.zshrc-local-post` | Runs after everything else |
| `~/.git-private` | Included by `~/.gitconfig` |
| `~/.config/nvim-local/lua/config/` | Extra `options.lua`, `keymaps.lua` and `autocmds.lua` for Neovim |
| `~/.config/nvim-local/lua/plugins/` | Extra Neovim plugins |

To leave something out on one machine, use `batfiles disable-action <id>` or
`batfiles disable-group <group>`. A single vim or zsh bundle needs an `id=` on
its line in `vim/bundles.txt` or `zsh-bundles.txt`; then disable
`vim-bundles.<id>` or `zsh-plugin-bundles.<id>`. Disabling does not remove
anything already installed.

## Agentic development sessions

`agentic-dev` opens a Zellij session for a project, with work, Claude and Codex
tabs. Add this to `~/.zshrc-local-post`:

```zsh
source ~/dotfiles/devtools/agentic-dev.zsh
```

It uses the `agentic-dev.kdl` layout next to the script, so keep the two files
together if you move them.

```zsh
agentic-dev                         # Current directory, e.g. foo -> foo-dev
agentic-dev --file docs/design.md   # Current directory with a startup file
agentic-dev batfiles
agentic-dev myapp --file docs/design.md
agentic-dev myapp --dir ~/work/myapp --session myapp-experiment
agentic-dev --help
```

**Names and paths**

- With no project name, it uses the current directory, and that directory's
  name: in `~/work/foo`, the session is `foo-dev`.
- With a project name, the directory defaults to `~/code/<project>` and the
  session to `<project>-dev`.
- With `--dir` but no project name, the name comes from that directory.
- `--session` overrides the session name in all cases.
- Relative `--dir` paths start from the calling directory, and relative `--file`
  paths from the project directory. Files need not exist yet. Write a path
  beginning with `-` as `./-path`.
- Without `--file`, Neovim starts with an empty buffer.

**Sessions**

- A live session is reused as it is. Options such as `--file` apply only to a
  fresh one.
- An exited session with a saved layout is resurrected by Zellij, which can
  restore old panes and leave commands waiting for confirmation. Use a different
  `--session` name for a fresh workspace.
- From inside Zellij it switches sessions; from outside it attaches. Calling it
  from the target session does nothing.

**Keys:** Ctrl+G composes a prompt in Neovim, using
`~/bin/zellij-prompt-compose`. Alt+G toggles Zellij's locked mode.

**Requirements:** Zsh, `nvim`, `claude` and `codex` on `PATH`, and a Zellij
version supporting `attach --create-background` and `action switch-session`
(developed against 0.45.1).

Shortcuts are plain aliases:

```zsh
alias batfiles-dev='agentic-dev batfiles'
alias myapp-dev='agentic-dev myapp --file docs/design.md'
```

## Interesting software

| Command | URL                                   | Description                | RPM     | Cargo   |
|---------|---------------------------------------|----------------------------|---------|---------|
| jq      | https://stedolan.github.io/jq/        | JSON Query/formatting tool | jq      | -       |
| fd      | https://github.com/sharkdp/fd         | `find` alternative         | fd-find | fd-find |
| eza     | https://eza.rocks/                    | `ls` alternative           | eza     | eza     |
| skim    | https://github.com/lotabout/skim      | Interactive fuzzy finder   | skim    | skim    |
| bat     | https://github.com/sharkdp/bat        | Fancy `cat`                | bat     | bat     |
| ack     | https://beyondgrep.com/               | `grep` alternative         | ack     | -       |
| ripgrep | https://github.com/BurntSushi/ripgrep | Another `grep` alternative | ripgrep | ripgrep |
| dua     | https://github.com/Byron/dua-cli      | Interactive `du`           | -       | dua-cli |
| sd      | https://github.com/chmln/sd           | Find and replace in files  | sd      | sd      |
| hexyl   | https://github.com/sharkdp/hexyl      | Command line hex viewer    | -       | hexyl   |

