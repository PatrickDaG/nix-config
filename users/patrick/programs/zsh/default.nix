{
  config,
  globals,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./starship.nix ];
  # save history in xdg data home
  # Completely disable caching
  home.sessionVariables.COMMA_CACHING = "0";

  # has to be enabled to support zsh reverse search
  programs.fzf = {
    enable = true;
    # copy terminal background
    colors.bg = lib.mkForce "#000000";
    historyWidget.zsh.command = "";
  };

  programs.zoxide.enable = true;

  programs.nix-index.enable = true;
  programs.nix-index.enableZshIntegration = false;
  programs.nix-index-database.comma.enable = true;

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    history = {
      extended = true;
      path = "${config.xdg.dataHome}/zsh/zsh_history";
      save = 1000000;
      share = false;
    };
    # This needs to be loaded befor zsh-fast-syntax-highlighting
    # is sourced as that overwrites all widgets to redraw with highlighting
    initContent = lib.mkMerge [
      (lib.mkBefore ''
        if autoload history-search-end; then
        	zle -N history-beginning-search-backward-end history-search-end
        	zle -N history-beginning-search-forward-end  history-search-end
        fi
      '')
      (builtins.readFile ./zshrc)
      # Report host:cwd to kitty as a user var (OSC 1337 SetUserVar). Unlike the
      # title, programs like nvim do not overwrite it and it passes through ssh.
      # clone-term reads it to open a new terminal on the same host and directory.
      ''
        function __clone_term_report() {
          [[ -n ''${KITTY_WINDOW_ID-} || -n ''${SSH_TTY-} ]] || return 0
          printf '\e]1337;SetUserVar=clone_term=%s\a' "$(print -rn -- "$HOST:$PWD" | base64 -w0)"
        }
        autoload -Uz add-zsh-hook
        add-zsh-hook precmd __clone_term_report
      ''
      # TODO: rename hex -> pty-proxy once on atuin 18.16
      # Herdr detects agents via the pane's foreground process; the pty-proxy
      # would hide everything behind its own PTY. HERDR_ENV supports the older
      # TUI, while HC_TERMINAL_ID identifies current herdr-core terminals.
      ''
        if [[ -z ''${HERDR_ENV-} && -z ''${HC_TERMINAL_ID-} ]]; then
          eval "$(atuin hex init zsh)"
        fi
      ''
    ];
    plugins = [
      {
        name = "fzf-tab";
        src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
      }
      {
        name = "fast-syntax-highlighting";
        src = "${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting";
      }
    ];
  };
  programs.atuin = {
    daemon.enable = true;
    enable = true;
    enableZshIntegration = true;
    flags = [
      "--disable-up-arrow"
    ];
    settings = {
      auto_sync = true;
      update_check = false;
      sync_address = "https://${globals.services.atuin.domain}";
      sync_frequency = "15m";
      workspaces = true;
      ui.columns = [
        "duration"
        "time"
        {
          type = "host";
          width = 10;
        }
        {
          type = "command";
          # This does not expand all available space only enough so the text fills
          # Meaning the directory is not on the right hand side
          expand = true;
        }
        {
          type = "directory";
          width = 30;
        }
      ];
      search = {
        filters = [
          "directory"
          "global"
          "session"
          "workspace"
        ];
      };
      ai.enabled = false;
      show_numeric_shortcuts = true;
      search_mode_shell_up_key_binding = "prefix";
      history_filter = [
        "^ "
        "^rm"
        "^[a-z,A-Z] "
      ];
    };
  };
  home.persistence."/state".directories = [
    ".local/share/zsh"
    ".local/share/zoxide"
    ".local/share/atuin"
  ];
}
