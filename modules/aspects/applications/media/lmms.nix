{
  den.aspects.applications.media.lmms = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.lmms
      ];
    };
  };
}
