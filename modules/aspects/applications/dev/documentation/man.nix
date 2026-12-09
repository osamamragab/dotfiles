{den, ...}: {
  den.aspects.applications.dev.documentation.man = {
    includes = [den.aspects.applications.dev.documentation.base];

    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.man-pages
        pkgs.man-pages-posix
      ];
      documentation.man = {
        enable = true;
        cache.enable = true;
        man-db.enable = false;
        mandoc.enable = true;
      };
    };
  };
}
