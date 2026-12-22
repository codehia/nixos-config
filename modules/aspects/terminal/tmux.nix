{
  den.aspects.terminal = {
    homeManager =
      { pkgs, ... }:
      {
        rose-pine.tmux = {
          settings = ''
            # left: mode + session, middle: window list, right: hostname + directory
            set -g @rose_pine_status_left_prepend_section '#{tmux_mode_indicator} '
            set -g @rose_pine_disable_active_window_menu 'on'
            set -g @rose_pine_window_status_separator ' | '
            # hostname written out: the plugin's own puts the icon after it (same icon)
            set -g @rose_pine_status_right_prepend_section '󰒋 #H '
            set -g @rose_pine_directory 'on'
          '';
          extraConfig = ''
            set -g popup-border-lines rounded
            # W: waiting after the prefix key, C: copy mode, S: synchronized panes, T: normal.
            # Its named colors are the terminal's, so Rosé Pine too.
            set -g @mode_indicator_prefix_prompt ' W '
            set -g @mode_indicator_copy_prompt ' C '
            set -g @mode_indicator_sync_prompt ' S '
            set -g @mode_indicator_empty_prompt ' T '

            # After the theme: fills in its placeholder.
            run-shell ${pkgs.tmuxPlugins.mode-indicator.rtp}
          '';
        };
        programs.tmux = {
          enable = true;
          shell = "${pkgs.fish}/bin/fish";
          terminal = "tmux-256color";
          historyLimit = 100000;
          prefix = "C-a";
          baseIndex = 1;
          newSession = true;
          tmuxp.enable = true;
          plugins = with pkgs.tmuxPlugins; [
            sensible
            tmux-fzf
          ];
          extraConfig = ''
            TMUX_FZF_OPTIONS="-p -w 90% -h 80% -m"

            bind -N "Split: new pane below" - split-window -v
            bind -N "Split: new pane on the right" _ split-window -h

            # pane navigation
            bind -N "Pane left" h select-pane -L
            bind -N "Pane down" j select-pane -D
            bind -N "Pane up" k select-pane -U
            bind -N "Pane right" l select-pane -R
            bind -N "Swap pane with the next one" > swap-pane -D
            bind -N "Swap pane with the previous one" < swap-pane -U

            # maximize current pane (toggle)
            bind -N "Zoom pane (toggle)" + resize-pane -Z

            # pane resizing
            bind -N "Resize pane left" -r H resize-pane -L 2
            bind -N "Resize pane down" -r J resize-pane -D 2
            bind -N "Resize pane up" -r K resize-pane -U 2
            bind -N "Resize pane right" -r L resize-pane -R 2

            # window navigation
            unbind N
            unbind P
            bind -N "Previous window" -r P previous-window
            bind -N "Next window" -r N next-window
            bind -N "Last active window" Tab last-window

            bind -N "Status bar on/off" b set-option status
            bind -N "Mouse on/off" m set-option -g mouse \; display-message 'Mouse #{?mouse,on,off}'

            # searchable list of all prefix keys; look-up only, Enter runs nothing
            bind -N "Search keybindings" Space display-popup -E -w 80% -h 80% "tmux list-keys -Na -T prefix | fzf --reverse --no-scrollbar --no-separator --gutter ' ' --prompt='keys> '"

            # -- display -------------------------------------------------------------------
            set -g status-justify absolute-centre # window list in the middle
            set -g pane-border-lines "double"
            set -g pane-border-status top
            set -g pane-border-format "#{?pane_active,#[reverse] #{pane_index} #{pane_current_command} #[noreverse], #{pane_index} #{pane_current_command} }"
            set -g pane-border-indicators both

            setw -g automatic-rename on   # rename window to reflect current program
            set -g renumber-windows on    # renumber windows when a window is closed
            set-hook -g session-created 'rename-session "#{b:pane_current_path}"' # name new sessions after their directory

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
