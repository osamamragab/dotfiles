{
  den.aspects.applications.shell.btop = {
    homeManager = {
      programs.btop = {
        enable = true;
        settings = {
          vim_keys = true;
          truecolor = true;
          force_tty = false;
          update_ms = 2000;
          terminal_sync = true;
          rounded_corners = true;
          theme_background = false;
        };
      };
    };
  };
}
