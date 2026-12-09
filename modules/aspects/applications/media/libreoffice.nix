{
  den.aspects.applications.media.libreoffice = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.libreoffice
      ];
    };
  };
}
