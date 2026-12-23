{
  config,
  pkgs,
  lib,
  hostName,
  ...
}:
{
  programs.tmux = {
    enable = true;
    baseIndex = 1;
    clock24 = true;
    escapeTime = 0;
    keyMode = "vi";
    customPaneNavigationAndResize = false;
    newSession = true;
    shortcut = "C-SPACE";
    terminal = "\${TERM}";

    plugins = with pkgs.tmuxPlugins; [
      battery
      tilish
    ];

    extraConfig = ''
      # [[ OPTIONS ]]
      set -as terminal-features "screen-256color:RGB"

      set -g renumber-windows on # automaticaly renumber-windows to fix gaps
      set -g status-position top # puts the status at the top
      set -g status-justify absolute-centre # center the bar
      set -g status-style "bg=default" # background of the header
      set -g window-status-current-style "fg=red bold" # current window
      set -g pane-active-border-style "fg=red" # active pane border
      set -g mouse on

      # [[ BINDS ]]
      # easely reload config file
      bind r source-file /etc/tmux.conf \; display-message "tmux.conf reloaded."

      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"

      bind y run "tmux neww -c '#{pane_current_path}' yazi"
      bind E show-environment -g # show environment vars
      bind f run "tmux neww ${config.my.paths.xdg.config_home}/scripts/tmux-session-dispensary"
      bind H run "~/.config/scripts/tmux-session-dispensary $HOME"
      bind D run "~/.config/scripts/tmux-session-dispensary /etc/nixos/dotfiles/"
      bind N run "~/.config/scripts/tmux-session-dispensary /etc/nixos/"
    ''
    + ''
      set -g status-right-length 50
      set -g status-right '${
        lib.optionalString (hostName == "nixos-school") "bat: #{battery_percentage} | "
      }%a %d-%h %H:%M'

      run-shell ${pkgs.tmuxPlugins.battery}/share/tmux-plugins/battery/battery.tmux
    ''
    + ''
      is_vim="ps -o state= -o comm= -t '#{pane_tty}' \
        | grep -iqE '^[^TXZ ]+ +(\\S+\\/)?g?(view|n?vim?x?)(diff)?$'"

      bind-key -n M-Q if-shell "$is_vim" "send-keys M-Q" "killp"

      bind-key -n M-h if-shell "$is_vim" "send-keys M-h" "select-pane -L"
      bind-key -n M-j if-shell "$is_vim" "send-keys M-j" "select-pane -D"
      bind-key -n M-k if-shell "$is_vim" "send-keys M-k" "select-pane -U"
      bind-key -n M-l if-shell "$is_vim" "send-keys M-l" "select-pane -R"

      bind-key -n M-H if-shell "$is_vim" "send-keys M-H" { swap-pane -s '{left-of}' }
      bind-key -n M-J if-shell "$is_vim" "send-keys M-J" { swap-pane -s '{down-of}' }
      bind-key -n M-K if-shell "$is_vim" "send-keys M-K" { swap-pane -s '{up-of}' }
      bind-key -n M-L if-shell "$is_vim" "send-keys M-L" { swap-pane -s '{right-of}' }

      bind-key -T copy-mode-vi M-h select-pane -L
      bind-key -T copy-mode-vi M-j select-pane -D
      bind-key -T copy-mode-vi M-k select-pane -U
      bind-key -T copy-mode-vi M-l select-pane -R

      bind-key -T copy-mode-vi M-H { swap-pane -s '{left-of}' }
      bind-key -T copy-mode-vi M-J { swap-pane -s '{down-of}' }
      bind-key -T copy-mode-vi M-K { swap-pane -s '{up-of}' }
      bind-key -T copy-mode-vi M-L { swap-pane -s '{right-of}' }

      set -g @tilish-default 'main-vertical'
      set -g @tilish-createauto 'off' # prevent auto-creation of windows

      run-shell ${pkgs.tmuxPlugins.tilish}/share/tmux-plugins/tilish/tilish.tmux
    '';
  };
}
