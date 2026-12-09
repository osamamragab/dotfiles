{
  den.aspects.applications.dev.networking.utils = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.mitmproxy
        pkgs.bettercap
      ];
    };
  };
}
