{
  den.aspects.disk.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.dysk
        pkgs.dust
        pkgs.parted
        pkgs.fdupes
        pkgs.smartmontools
      ];
    };
  };
}
