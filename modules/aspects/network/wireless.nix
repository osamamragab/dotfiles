{
  den.aspects.network.wireless = {
    nixos = {
      lib,
      config,
      ...
    }: {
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
        wireless = lib.mkIf (!config.networking.networkmanager.enable) {
          enable = true;
          userControlled = true;
          enableHardening = true;
          scanOnLowSignal = true;
        };
      };
    };

    homeManager = {
      pkgs,
      lib,
      osConfig ? null,
      ...
    }: {
      home.packages =
        lib.optional (osConfig.networking.wireless.enable or false) pkgs.impala;
    };
  };
}
