{
  den.aspects.base = {
    nixos.hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General.Experimental = true;
    };

    homeManager.services.mpris-proxy.enable = true;
  };
}
