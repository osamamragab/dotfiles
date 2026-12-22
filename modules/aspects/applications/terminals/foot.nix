{
  den.aspects.applications.terminals.foot = {
    homeManager = {
      pkgs,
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
            find-next = "Control+n";
            find-prev = "Control+p";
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

      home.sessionVariables.TERMINAL = lib.mkDefault (
        if cfg.server.enable
        then lib.getExe' cfg.package "footclient"
        else lib.getExe' cfg.package "foot"
      );

      xdg.terminal-exec.settings.default =
        if cfg.server.enable
        then ["footclient.desktop" "foot.desktop"]
        else ["foot.desktop"];

      home.file = let
        # support xdg-terminal-exec arguments.
        # https://codeberg.org/dnkl/foot/pulls/2414
        desktopEntries = pkgs.runCommandLocal "foot-desktop-entries" {} ''
          for entry in foot footclient; do
            install -Dm644 "${cfg.package}/share/applications/$entry.desktop" "$out/$entry.desktop"
            printf "\n%s\n" \
              "X-TerminalArgExec=--" \
              "X-TerminalArgAppId=--app-id=" \
              "X-TerminalArgTitle=--title=" \
              "X-TerminalArgDir=--working-directory=" >>"$out/$entry.desktop"
          done
        '';
      in {
        "${config.xdg.dataHome}/applications/foot.desktop".source = "${desktopEntries}/foot.desktop";
        "${config.xdg.dataHome}/applications/footclient.desktop".source = "${desktopEntries}/footclient.desktop";
      };
    };
  };
}
