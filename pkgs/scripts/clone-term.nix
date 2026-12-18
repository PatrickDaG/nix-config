{
  writeShellApplication,
  coreutils,
  xdotool,
  jq,
}:
writeShellApplication {
  name = "clone-term";
  runtimeInputs = [
    coreutils
    xdotool
    jq
  ];
  text = ''
    # Open a new terminal on the same host and in the same directory as the
    # focused kitty window or herdr pane. Kitty windows are queried over the
    # remote control socket: the clone_term user var (set by zsh on every
    # prompt, also through ssh) holds host:cwd, and the foreground ssh client
    # provides the destination and options (including -J).

    warnings=()
    warn() {
      printf 'clone-term: %s\n' "$*" >&2
      warnings+=("clone-term: $*")
    }

    launch_local() {
      if [[ -d $1 ]]; then
        exec "$TERMINAL" --detach -d "$1"
      fi
      warn "could not detect the cwd, starting in home directory"
      # shellcheck disable=SC2016
      exec "$TERMINAL" --detach -d "$HOME" \
        sh -c 'printf "%s\n" "$@" >&2; exec "''${SHELL:-/bin/sh}"' clone-term "''${warnings[@]}"
    }

    # launch_remote DIR SSH_ARGS...
    launch_remote() {
      local dir=$1 cmd=""
      shift
      [[ -n $dir ]] || warn "could not detect the remote cwd, starting in home directory"
      if [[ ''${#warnings[@]} -gt 0 ]]; then
        cmd+="printf '%s\\n' $(printf '%q ' "''${warnings[@]}") >&2; "
      fi
      if [[ -n $dir ]]; then
        cmd+=$(printf 'cd %q || printf "%%s\\n" %q >&2; ' "$dir" "clone-term: cannot cd to $dir")
      fi
      # shellcheck disable=SC2016
      cmd+='exec "''${SHELL:-/bin/sh}" -l'
      exec "$TERMINAL" --detach -d "$HOME" ssh -t "$@" "$cmd"
    }

    # Keep the options and destination of an ssh command line, drop the remote
    # command and options that prevent an interactive session.
    ssh_args() {
      local arg opts j
      hop=()
      while [[ $# -gt 0 ]]; do
        arg=$1
        shift
        case "$arg" in
          -T | -N | -f | -n) ;;
          --)
            hop+=("$@")
            break
            ;;
          -?*)
            hop+=("$arg")
            opts=''${arg#-}
            for ((j = 0; j < ''${#opts}; j++)); do
              if [[ BbcDEeFIiJLlmOoPpQRSWw == *"''${opts:j:1}"* ]]; then
                # The option argument is either attached or the next word.
                if [[ $j -eq $((''${#opts} - 1)) && $# -gt 0 ]]; then
                  hop+=("$1")
                  shift
                fi
                break
              fi
            done
            ;;
          *)
            hop+=("$arg")
            break
            ;;
        esac
      done
    }

    clone_kitty() {
      local win uv host dir
      win=$(kitten @ --to "unix:''${XDG_RUNTIME_DIR:-/run/user/$UID}/kitty-$1" ls | jq -ce '
        first(.[] | select(.is_active) | .tabs[] | select(.is_active) | .windows[] | select(.is_active))
      ') || {
        warn "could not query kitty over its remote control socket"
        launch_local ""
      }
      uv=$(jq -r '.user_vars.clone_term // ""' <<<"$win")
      host=''${uv%%:*}
      dir=''${uv#*:}

      # The ProxyJump helper (ssh -W) shares the foreground process group.
      readarray -d "" -t cmdline < <(jq -j '
        first(.foreground_processes[].cmdline
          | select((.[0] | test("(^|/)ssh$")) and (index("-W") | not)))
        | .[1:][] + "\u0000"
      ' <<<"$win")
      if [[ ''${#cmdline[@]} -gt 0 ]]; then
        ssh_args "''${cmdline[@]}"
        # Without the zsh hook on the remote host the var still holds the local cwd.
        if [[ -z $uv || $host == "$(uname -n)" ]]; then
          dir=""
        fi
        launch_remote "$dir" "''${hop[@]}"
      fi

      if [[ -z $uv || $host != "$(uname -n)" ]]; then
        dir=$(jq -r '.cwd // ""' <<<"$win")
      fi
      launch_local "$dir"
    }

    # Herdr GUI panes run under herdr-core, not under the window process.
    clone_herdr() {
      local pane line term_id machine info dir target
      if ! pane=$(herdr-app status | jq -er '.focused_pane') ||
        ! line=$(herdr-app ls | jq -er --arg pane "$pane" '
          first(.spaces[] as $s | $s.tabs[].terminals[]
            | select(.pane == $pane) | "\(.terminal)\t\($s.machine // "")")
        ') ||
        ! info=$(hc get --json "''${line%%$'\t'*}"); then
        warn "could not query herdr for the focused pane"
        launch_local ""
      fi
      term_id=''${line%%$'\t'*}
      machine=''${line#*$'\t'}
      dir=$(jq -r '.foreground.cwd // .cwd // ""' <<<"$info")
      if jq -e '.foreground.argv[0] // "" | test("(^|/)ssh$")' <<<"$info" >/dev/null; then
        warn "ssh sessions inside herdr panes are not followed, opening $term_id instead"
      fi
      if [[ -z $machine ]]; then
        launch_local "$dir"
      fi
      target=$(hc machine ls --json | jq -er --arg m "$machine" '
        first(.machines[] | select(.name == $m) | .target // .host)
      ') || target=$machine
      launch_remote "$dir" "$target"
    }

    case "''${XDG_CURRENT_DESKTOP-}" in
      sway) pid=$(swaymsg -t get_tree | jq -er 'first(.. | select(.type?) | select(.focused == true)).pid') ;;
      Hyprland) pid=$(hyprctl activewindow -j | jq -er '.pid') ;;
      niri) pid=$(niri msg -j focused-window | jq -er '.pid') ;;
      *) pid=$(xdotool getwindowfocus getwindowpid) ;;
    esac 2>/dev/null || pid=""

    if [[ ! $pid =~ ^[1-9][0-9]*$ ]]; then
      warn "could not detect the focused window"
      launch_local ""
    fi
    case "$(readlink "/proc/$pid/exe")" in
      */herdr-app | */.herdr-app-wrapped) clone_herdr ;;
      */kitty | */.kitty-wrapped) clone_kitty "$pid" ;;
      *)
        warn "focused window is neither kitty nor herdr"
        launch_local ""
        ;;
    esac
  '';
}
