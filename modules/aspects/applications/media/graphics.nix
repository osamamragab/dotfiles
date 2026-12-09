{
  den.aspects.applications.media.graphics = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.gimp
        pkgs.krita
        pkgs.inkscape
      ];
    };
  };

  den.aspects.applications.media.graphics."3d" = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.blender
      ];
    };
  };
}
