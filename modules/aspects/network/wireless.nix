{
  den.aspects.network.wireless = {
    nixos = {config, ...}: {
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
          userControlled = !config.networking.networkmanager.enable;
          enableHardening = true;
          scanOnLowSignal = true;
        };
      };
    };

    homeManager = {
      pkgs,
      lib,
      osConfig,
      ...
    }: {
      home.packages =
        lib.optional
        (osConfig.networking.wireless.enable
          && !osConfig.networking.networkmanager.enable)
        pkgs.impala;
    };
  };
}
