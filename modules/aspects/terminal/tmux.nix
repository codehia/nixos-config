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
            # dotbar # replaced by rose-pine + mode-indicator (rose-pine.nix)
            sensible
            tmux-fzf
          ];
          extraConfig = ''
            TMUX_FZF_OPTIONS="-p -w 90% -h 80% -m"

            # split current window horizontally
            bind -N "Split: new pane below" - split-window -v
            # split current window vertically
            bind -N "Split: new pane on the right" _ split-window -h

            # pane navigation
            bind -N "Pane left" h select-pane -L  # move left
            bind -N "Pane down" j select-pane -D  # move down
            bind -N "Pane up" k select-pane -U  # move up
            bind -N "Pane right" l select-pane -R  # move right
            bind -N "Swap pane with the next one" > swap-pane -D       # swap current pane with the next one
            bind -N "Swap pane with the previous one" < swap-pane -U       # swap current pane with the previous one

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
            bind -N "Previous window" -r P previous-window # select previous window
            bind -N "Next window" -r N next-window     # select next window
            bind -N "Last active window" Tab last-window      # move to last active window

            # Toggle status bar
            bind-key -N "Status bar on/off" b set-option status
            # Toggle mouse on/off
            bind-key -N "Mouse on/off" m  set-option -g mouse \; display-message 'Mouse #{?mouse,on,off}'

            # searchable list of all prefix keys; look-up only, Enter runs nothing
            bind -N "Search keybindings" Space display-popup -E -w 80% -h 80% "tmux list-keys -Na -T prefix | fzf --reverse --no-scrollbar --no-separator --gutter ' ' --prompt='keys> '"

            # -- display -------------------------------------------------------------------
            set -g status-justify absolute-centre # window list; rose-pine sets left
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
