{den, ...}: {
  den.aspects.hardware.audio = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      security.rtkit.enable = true;
      services.pulseaudio.enable = lib.mkForce false;
      services.pipewire = {
        enable = true;
        wireplumber.enable = true;
        pulse.enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
      };

      environment.systemPackages = [
        pkgs.alsa-utils
      ];

      users.groups.audio.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };

    homeManager = {
      pkgs,
      lib,
      host,
      ...
    }: let
      hasDesktop = host.hasAspect den.aspects.roles.desktop;
    in {
      home.packages =
        [
          pkgs.wiremix
          pkgs.playerctl
        ]
        ++ lib.optional hasDesktop pkgs.helvum;

      services.pipewire = {
        enable = true;
        configs = {
          "10-rates" = {
            "context.properties" = {
              "default.clock.rate" = 48000;
              "default.clock.allowed-rates" = [
                44100
                48000
                88200
                96000
                176400
                192000
              ];
              "default.clock.quantum" = 1024;
              "default.clock.min-quantum" = 32;
              "default.clock.max-quantum" = 8192;
            };
          };
        };
        wireplumber = {
          enable = true;
          configs = {
            bluez = {
              "monitor.bluez.properties" = {
                "bluez5.enable-sbc-xq" = true;
                "bluez5.enable-msbc" = true;
                "bluez5.enable-hw-volume" = true;
                "bluez5.codecs" = ["sbc" "sbc-xq"];
              };
            };
            disable-camera = {
              "wireplumber.profiles" = {
                main = {
                  "monitor.libcamera" = "disabled";
                };
              };
            };
            disable-suspension = {
              "monitor.alsa.rules" = [
                {
                  matches = [
                    {"node.name" = "~alsa_input.*";}
                    {"node.name" = "~alsa_output.*";}
                  ];
                  actions.update-props = {"session.suspend-timeout-seconds" = 0;};
                }
              ];
              "monitor.bluez.rules" = [
                {
                  matches = [
                    {"node.name" = "~bluez_input.*";}
                    {"node.name" = "~bluez_output.*";}
                  ];
                  actions.update-props = {"session.suspend-timeout-seconds" = 0;};
                }
              ];
            };
          };
        };
      };
    };
  };
}
