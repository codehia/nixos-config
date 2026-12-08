{
  den.aspects.terminal = {
    homeManager =
      { pkgs, ... }:
      {
        programs.tmux = {
          shell = "${pkgs.fish}/bin/fish";
          terminal = "tmux-256color";
          historyLimit = 100000;
          enable = true;
          prefix = "C-a";
          baseIndex = 1;
          newSession = true;
          tmuxp.enable = true;
          plugins = with pkgs.tmuxPlugins; [
            dotbar
            sensible
            tmux-fzf
            {
              plugin = tmux-which-key;
              # store path is read-only; plugin must write config.yaml under XDG dirs
              # XDG copies keep the store's read-only mode, so the rebuild can't overwrite
              # init.tmux and aborts before binding; use the prebuilt default menu instead.
              extraConfig = ''
                set -g @tmux-which-key-xdg-enable 1
                set -g @tmux-which-key-disable-autobuild 1
              '';
            }
          ];
          extraConfig = ''
            TMUX_FZF_OPTIONS="-p -w 90% -h 80% -m"

            # split current window horizontally
            bind - split-window -v
            # split current window vertically
            bind _ split-window -h

            # pane navigation
            bind h select-pane -L  # move left
            bind j select-pane -D  # move down
            bind k select-pane -U  # move up
            bind l select-pane -R  # move right
            bind > swap-pane -D       # swap current pane with the next one
            bind < swap-pane -U       # swap current pane with the previous one

            # maximize current pane (toggle)
            bind + resize-pane -Z

            # pane resizing
            bind -r H resize-pane -L 2
            bind -r J resize-pane -D 2
            bind -r K resize-pane -U 2
            bind -r L resize-pane -R 2

            # window navigation
            unbind N
            unbind P
            bind -r P previous-window # select previous window
            bind -r N next-window     # select next window
            bind Tab last-window      # move to last active window

            # Toggle status bar
            bind-key b set-option status
            # Toggle mouse on/off
            bind-key m  set-option -g mouse \; display-message 'Mouse #{?mouse,on,off}'

            # -- display -------------------------------------------------------------------
            set -g pane-active-border-style "bg=default,fg=colour166"
            set -g pane-border-style "bg=default,fg=colour245"
            set -g pane-border-lines "double"
            set -g pane-border-status top
            set -g pane-border-format "#{?pane_active,#[reverse] #{pane_index} #{pane_current_command} #[noreverse], #{pane_index} #{pane_current_command} }"
            set -g pane-border-indicators both


            setw -g automatic-rename on   # rename window to reflect current program
            set -g renumber-windows on    # renumber windows when a window is closed

            set -g set-titles on          # set terminal title

            set -g display-panes-time 800 # slightly longer pane indicators display time
            set -g display-time 1000      # slightly longer status messages display time

            set -g status-interval 10     # redraw status line every 10 seconds

            # clear both screen and history
            bind -n C-l send-keys C-l \; run 'sleep 0.2' \; clear-history
          '';
        };
      };
  };
}
