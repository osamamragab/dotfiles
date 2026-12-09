{
  den.aspects.network.wireless = {
    nixos = {
      boot.extraModprobeConfig = ''
        options iwlwifi power_save=1
        options iwlwifi power_level=1
        options iwlmvm power_scheme=3
      '';

      networking = {
        networkmanager.wifi = {
          backend = "wpa_supplicant";
          powersave = true;
        };
        wireless = {
          enable = true;
          userControlled = true;
          enableHardening = true;
          scanOnLowSignal = true;
        };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.impala
      ];
    };
  };
}
