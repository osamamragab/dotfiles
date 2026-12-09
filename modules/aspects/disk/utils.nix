{
  den.aspects.disk.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        dysk
        dust
        parted
        fdupes
        smartmontools
      ];
    };
  };
}
