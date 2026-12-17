{
  den.aspects.core.keyd = {
    nixos = {
      pkgs,
      lib,
      config,
      host,
      ...
    }: let
      cfg = config.services.keyd;
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
      mkSettings = settings:
        settings |> lib.recursiveUpdate (cfg.keyboards.default.settings or {});
    in {
      services.keyd = {
        enable = true;
        keyboards = {
          default = {
            ids = ["*"];
            settings = {
              main = {
                capslock = "overload(control, esc)";
              };
            };
          };
          redragon-k613 = {
            ids = ["k:258a:002a"];
            settings = mkSettings {
              main = {
                esc = "`";
              };
            };
          };
        };
      };

      systemd.services.keyd.serviceConfig.CapabilityBoundingSet = lib.mkAfter ["CAP_SETGID"];

      users.groups.keyd.members = userNames;
      users.groups.input.members = userNames;

      environment.etc."libinput/local-overrides.quirks" = {
        source = (pkgs.formats.ini {}).generate "libinput-local-overrides.quirks" {
          "Serial Keyboards" = {
            MatchUdevType = "keyboard";
            MatchName = "keyd virtual keyboard";
            AttrKeyboardIntegration = "internal";
          };
        };
      };
    };

    homeManager = {
      pkgs,
      lib,
      ...
    }: {
      home.packages = [
        pkgs.keyd
      ];

      xdg.configFile."keyd/app.conf".source = (pkgs.formats.ini {}).generate "app.conf" (
        lib.genAttrs [
          "firefox"
          "org-mozilla-firefox"
          "chromium"
          "org-chromium-chromium"
        ]
        (_: {
          "control.y" = "C-c";
          "control.p" = "C-v";
        })
      );
    };
  };
}
