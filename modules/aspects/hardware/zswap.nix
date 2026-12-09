{
  den.aspects.hardware.zswap = {
    nixos = {lib, ...}: {
      boot.zswap = {
        enable = true;
        compressor = "zstd";
        shrinkerEnabled = true;
        maxPoolPercent = lib.mkDefault 50;
        acceptThresholdPercent = lib.mkDefault 90;
      };
    };
  };
}
