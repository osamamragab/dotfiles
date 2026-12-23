{
  den.aspects.applications.dev.networking.utils = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.iperf3
        pkgs.mitmproxy
        pkgs.bettercap
      ];
    };
  };
}
