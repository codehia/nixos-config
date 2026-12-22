{
  den.aspects.terminal = {
    homeManager.programs.kitty = {
      enable = true;
      enableGitIntegration = true;
      shellIntegration.mode = "no-rc no-cursor";
      settings = {
        cursor_shape = "block";
        cursor_blink_interval = 0;
        cursor = "#e0def4";
        cursor_text_color = "#191724";
        enable_audio_bell = false;
        window_padding_width = 4;
        remember_window_size = false;
      };
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 14;
      };
    };
  };
}
