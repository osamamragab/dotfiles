{
  den.aspects.applications.media.archives = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.atool
        pkgs.bzip3
        pkgs.bzip2
        pkgs.p7zip
        pkgs.zip
        pkgs.unzip
        pkgs.rar
        pkgs.unrar
      ];
    };
  };
}
