{
  den.aspects.desktop.foot = {
    homeManager = {
      lib,
      config,
      ...
    }: let
      cfg = config.programs.foot;
    in {
      programs.foot = {
        enable = true;
        server = {
          enable = true;
          systemdTarget = config.wayland.systemd.target;
        };
        settings = {
          main = {
            dpi-aware = "no";
          };
          key-bindings = {
            unicode-input = "none";
            spawn-terminal = "Control+Shift+Return";
            clipboard-copy = "Control+Shift+y";
            clipboard-paste = "Control+Shift+p";
            scrollback-up-line = "Control+Shift+k";
            scrollback-down-line = "Control+Shift+j";
            scrollback-up-half-page = "Control+Shift+u";
            scrollback-down-half-page = "Control+Shift+d";
            show-urls-launch = "Control+Shift+o";
            show-urls-copy = "Control+Shift+i";
            pipe-command-output = "[wl-copy] Control+Shift+c";
          };
          search-bindings = {
            find-next = "Control+Shift+n";
            find-prev = "Control+Shift+p";
            clipboard-paste = "Control+Shift+p";
            scrollback-up-line = "Control+Shift+k";
            scrollback-down-line = "Control+Shift+j";
            scrollback-up-half-page = "Control+Shift+u";
            scrollback-down-half-page = "Control+Shift+d";
          };
          cursor = {
            style = "block";
            unfocused-style = "hollow";
            blink = "no";
            blink-rate = 0;
          };
        };
      };

      home.sessionVariables = {
        TERMINAL = let
          exe = lib.getExe' cfg.package;
        in
          if cfg.server.enable
          then exe "footclient"
          else exe "foot";
      };

      xdg.terminal-exec.settings.default =
        if cfg.server.enable
        then ["footclient.desktop" "foot.desktop"]
        else ["foot.desktop"];
    };
  };
}
