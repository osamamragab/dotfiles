{
  den.aspects.applications.shell.utils = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.jq
        pkgs.entr
      ];
    };
  };
}
