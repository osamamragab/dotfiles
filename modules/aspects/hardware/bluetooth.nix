{
  den.aspects.hardware.bluetooth = {
    nixos = {pkgs, ...}: {
      boot.kernelModules = ["btusb"];

      hardware.bluetooth = {
        enable = true;
        package = pkgs.bluez-experimental;
        powerOnBoot = true;
        settings = {
          Policy.AutoEnable = true;
          General = {
            Class = "0x000100";
            Privacy = "device";
            Experimental = true;
            FastConnectable = true;
            KernelExperimental = true;
            MultiProfile = "multiple";
            JustWorksRepairing = "always";
          };
        };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.bluetui
      ];

      services.mpris-proxy.enable = true;
    };
  };
}
