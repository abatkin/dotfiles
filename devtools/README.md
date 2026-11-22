# Agentic development sessions

Add this to `~/.zshrc-local-post`:

```zsh
source ~/dotfiles/devtools/agentic-dev.zsh
```

The function finds `agentic-dev.kdl` alongside the sourced script and passes its
absolute path to Zellij. No layout symlink or generated configuration is needed.
Keep the two files together if you move them.

```zsh
agentic-dev                         # Current directory, e.g. foo -> foo-dev
agentic-dev --file docs/design.md   # Current directory with a startup file
agentic-dev batfiles
agentic-dev myapp --file docs/design.md
agentic-dev myapp --dir ~/work/myapp --session myapp-experiment
agentic-dev --help
```

Without a project name, the project directory is the current directory and its
last component supplies the name: running `agentic-dev` in `~/code/foo` or
`~/work/foo` uses that directory and the session `foo-dev`. With an explicit
project name, the directory defaults to `~/code/<project>` and the session name
to `<project>-dev`. With `--dir` but no project name, the name comes from the
specified directory instead. `--session` can override the session name in all cases.

Relative `--dir` paths are resolved from the calling directory;
relative `--file` paths are resolved from the project directory. File paths can
contain spaces, and files need not exist yet. Omit `--file` to start Neovim with
an empty buffer. To pass a path beginning with `-`, prefix it with `./`.

To retain the old shortcut, replace the old `batfiles-dev()` definition with:

```zsh
alias batfiles-dev='agentic-dev batfiles'
```

Other shortcuts can supply their own startup file:

```zsh
alias myapp-dev='agentic-dev myapp --file docs/design.md'
```

The layout keeps the original work, Claude, and Codex tabs and prompt-editor
keybindings. It expects `nvim`, `claude`, and `codex` on PATH; the agent tabs use
interactive login Zsh shells, as in the original layout. Ctrl+G runs the existing
`~/bin/zellij-prompt-compose` helper. Alt+G toggles Zellij's locked mode.

The launcher first creates a detached session if needed, passing
`AGENTIC_DEV_FILE` to the new server. The editor pane reads that variable through
`sh`. It then attaches from outside Zellij or switches sessions from inside.
Calling it from the target session itself does nothing.

An existing live session is reused without restarting its panes or changing its
environment. Startup options such as `--file` apply to a fresh session. An exited
session with a saved layout follows Zellij's normal resurrection behavior, which
can restore old panes and leave commands waiting for confirmation. Use a different
`--session` name when you want a fresh workspace alongside an existing one.

Requires Zsh and a Zellij version supporting `attach --create-background` and
`action switch-session` (developed against Zellij 0.45.1).
