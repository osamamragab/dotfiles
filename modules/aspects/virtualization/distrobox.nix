{
  den.aspects.virtualization.distrobox = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.distrobox
      ];
    };
  };
}
