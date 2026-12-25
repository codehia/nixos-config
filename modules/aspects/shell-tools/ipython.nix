{
  den.aspects.shell-tools = {
    homeManager.xdg.configFile."ipython/profile_default/ipython_config.py".text = ''
      c = get_config()

      # Fixes invisible text in the completion menu.
      c.TerminalInteractiveShell.true_color = True

      c.TerminalInteractiveShell.autoindent = True
      c.TerminalInteractiveShell.auto_match = True

      c.TerminalIPythonApp.display_banner = False
      c.TerminalInteractiveShell.enable_tip = False
      c.TerminalInteractiveShell.confirm_exit = False
      c.TerminalInteractiveShell.term_title_format = "ipython: {cwd}"

      c.InteractiveShell.history_length = 50000
    '';
  };
}
