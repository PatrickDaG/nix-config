{
  writeShellApplication,
  ps,
  procps,
  xdotool,
  jq,
}:
writeShellApplication {
  name = "clone-term";
  runtimeInputs = [
    ps
    procps
    xdotool
    jq
  ];
  text = ''

    focused_pid() {
      case "''${XDG_CURRENT_DESKTOP-}" in
        sway) swaymsg -t get_tree | jq -er '.. | select(.type?) | select(.focused==true).pid' ;;
        Hyprland) hyprctl activewindow -j | jq -er '.pid' ;;
        niri) niri msg -j focused-window | jq -er '.pid' ;;
        *) xdotool getwindowfocus getwindowpid ;;
      esac
    }

    herdr_cwd() {
      local pane terminal_id
      pane=$(herdr-app status | jq -er '.focused_pane') || return 1
      terminal_id=$(herdr-app ls | jq -er --arg pane "$pane" '
        .spaces[]
        | select(.machine == null or .machine == "")
        | .tabs[].terminals[]
        | select(.pane == $pane)
        | .terminal
      ') || return 1
      hc get --json "$terminal_id" | jq -er '.foreground.cwd // .cwd'
    }

    recurse() {
      local -a children
      local child
      readarray -t children < <(pgrep -P "$1")
      for child in "''${children[@]}"; do
        if [[ "$(readlink -e "/proc/$child/exe")" == *zsh* ]] && [[ $2 -gt $maxdepth ]]; then
          selected=$child
          maxdepth=$2
        fi
        recurse "$child" "$(( $2 + 1 ))"
      done
    }

    focused_cwd() {
      local parent selected=0 maxdepth=0
      parent=$(focused_pid) || return 1
      [[ $parent =~ ^[1-9][0-9]*$ ]] || return 1

      # Herdr GUI panes run under herdr-core, not under the window process.
      case "$(readlink "/proc/$parent/exe")" in
        */herdr-app|*/.herdr-app-wrapped)
          herdr_cwd
          ;;
        *)
          recurse "$parent" 1
          [[ $selected != 0 ]] || return 1
          readlink -e "/proc/$selected/cwd"
          ;;
      esac
    }

    if ! cwd=$(focused_cwd 2>/dev/null) || [[ ! -d $cwd ]]; then
      cwd=$HOME
    fi

    exec "$TERMINAL" --detach -d "$cwd"
  '';
}
