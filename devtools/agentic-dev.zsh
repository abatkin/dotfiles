# Source this file from ~/.zshrc-local-post.
# Resolve the sibling layout now, while %x identifies this sourced file.
typeset -g _AGENTIC_DEV_LAYOUT="${${(%):-%x}:A:h}/agentic-dev.kdl"

agentic-dev() {
    emulate -L zsh

    local project_name='' project_dir='' session='' editor_file=''
    local layout="$_AGENTIC_DEV_LAYOUT"

    while (( $# )); do
        case "$1" in
            -h|--help)
                cat <<'HELP'
Usage: agentic-dev [project] [options]

  -d, --dir PATH       Override the project directory
  -f, --file PATH      File to open in Neovim, relative to the project directory
  -s, --session NAME   Zellij session name (default: <project>-dev)
  -h, --help           Show this help

With no project, use the current directory and its last component as the name.
With a project, default to ~/code/<project>. With --dir but no project, derive
the name from that directory instead.
With no --file, Neovim starts with an empty buffer. Absolute file paths work too.
Session names must start with a letter or digit and contain only letters,
digits, dots, underscores, and hyphens.

Examples:
  agentic-dev
  agentic-dev --file docs/plan.md
  agentic-dev batfiles
  agentic-dev myapp --file docs/plan.md
  agentic-dev myapp --dir ~/work/myapp --session myapp-experiment

Existing sessions are reused; startup options do not change their running panes.
Saved sessions follow Zellij's normal resurrection behavior.
HELP
                return 0
                ;;
            -d|--dir|-f|--file|-s|--session)
                if (( $# < 2 )) || [[ -z "$2" || "$2" == -* ]]; then
                    print -u2 -r -- "agentic-dev: $1 requires a value"
                    return 2
                fi
                case "$1" in
                    -d|--dir) project_dir="$2" ;;
                    -f|--file) editor_file="$2" ;;
                    -s|--session) session="$2" ;;
                esac
                shift 2
                ;;
            -*)
                print -u2 -r -- "agentic-dev: unknown option: $1 (see --help)"
                return 2
                ;;
            *)
                if [[ -n "$project_name" ]]; then
                    print -u2 -r -- "agentic-dev: unexpected argument: $1 (see --help)"
                    return 2
                fi
                project_name="$1"
                shift
                ;;
        esac
    done

    if [[ -z "$project_name" ]]; then
        project_dir="${project_dir:-$PWD}"
        project_name="${project_dir:a:t}"
    fi

    project_dir="${project_dir:-$HOME/code/$project_name}"
    project_dir="${project_dir:A}"
    session="${session:-$project_name-dev}"

    if [[ "$session" != [[:alnum:]]* || "$session" == *[^[:alnum:]_.-]* ]]; then
        print -u2 -r -- "agentic-dev: invalid session name: $session (see --help)"
        return 2
    fi
    if [[ ! -d "$project_dir" ]]; then
        print -u2 -r -- "agentic-dev: project directory does not exist: $project_dir"
        return 1
    fi
    if [[ ! -r "$layout" ]]; then
        print -u2 -r -- "agentic-dev: layout is not readable: $layout"
        return 1
    fi
    if (( ! $+commands[zellij] )); then
        print -u2 -r -- 'agentic-dev: zellij is not installed or is not on PATH'
        return 1
    fi

    # Calling the launcher again in the target session is already a success.
    if [[ -n "${ZELLIJ:-}" && "${ZELLIJ_SESSION_NAME:-}" == "$session" ]]; then
        return 0
    fi

    if [[ -n "$editor_file" && "$editor_file" != /* ]]; then
        editor_file="$project_dir/$editor_file"
    fi

    # Create from this process so the new server inherits the requested file.
    # switch-session alone does not forward this shell's environment.
    # Clear parent-session identity only for this background creation command.
    (
        builtin cd -- "$project_dir" || exit 1
        command env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID \
            AGENTIC_DEV_FILE="$editor_file" \
            zellij attach --create-background "$session" options \
            --default-layout "$layout" --default-cwd "$project_dir"
    ) || return $?

    if [[ -n "${ZELLIJ:-}" ]]; then
        command zellij action switch-session "$session" \
            --layout "$layout" --cwd "$project_dir"
    else
        # Supply the layout's client configuration (including keybindings) too.
        command zellij attach "$session" options --default-layout "$layout"
    fi
}
