{
  den.aspects.hardware.zram = {
    nixos = {lib, ...}: {
      zramSwap = {
        enable = true;
        algorithm = "zstd";
        priority = lib.mkDefault 5;
        memoryPercent = lib.mkDefault 30;
      };

      services.earlyoom = {
        enable = true;
        freeSwapThreshold = 100;
        freeSwapKillThreshold = 100;
        freeMemThreshold = 5;
        freeMemKillThreshold = 2;
      };
    };
  };
}
