{
  den.aspects.applications.media.cad = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.kicad
        pkgs.freecad
        pkgs.openscad
      ];
    };
  };
}
