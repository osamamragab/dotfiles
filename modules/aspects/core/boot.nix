{
  den.aspects.core.boot = {
    nixos = {lib, ...}: {
      boot = {
        tmp = {
          useTmpfs = lib.mkDefault true;
          tmpfsSize = lib.mkDefault "50%";
          cleanOnBoot = lib.mkDefault true;
        };
        kernelParams = [
          "mitigations=off"
          "boot.shell_on_fail"
        ];
        blacklistedKernelModules = ["pcspkr" "snd_pcsp"];
        initrd = {
          compressor = "zstd";
          systemd.network.wait-online.enable = false;
        };
        loader = {
          efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
          };
          systemd-boot = {
            enable = true;
            configurationLimit = lib.mkDefault 10;
            consoleMode = "keep";
          };
        };
      };
    };

    plymouth = {
      nixos = {
        pkgs,
        lib,
        config,
        ...
      }: {
        boot = {
          consoleLogLevel = 3;
          kernelParams = [
            "quiet"
            "splash"
            "udev.log_priority=3"
            "rd.udev.log_level=3"
            "rd.systemd.show_status=auto"
          ];
          plymouth = {
            enable = true;
            theme = lib.mkDefault "hud_3";
            themePackages = [
              (pkgs.adi1090x-plymouth-themes.override {
                selected_themes = [config.boot.plymouth.theme];
              })
            ];
          };
        };
      };
    };
  };
}
