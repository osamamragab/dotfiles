{
  den.aspects.applications.dev.editors.vis = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.vis
      ];
    };

    homeManager = {lib, ...}: {
      home = {
        shellAliases = {
          e = lib.mkDefault "vis";
        };
        sessionVariables = {
          EDITOR = lib.mkDefault "vis";
          VISUAL = lib.mkDefault "vis";
        };
      };
      xdg.configFile."vis" = {
        source = ./vis;
        recursive = true;
      };
    };
  };
}
