{
  den.aspects.network.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.lsof
        pkgs.curl
        pkgs.wget
        pkgs.rsync
        pkgs.netcat
        pkgs.tcpdump
        pkgs.ethtool
        pkgs.dnsutils
        pkgs.inetutils
        pkgs.traceroute
        pkgs.speedtest-cli
      ];
    };

    homeManager = {pkgs, ...}: {
      home = {
        packages = [
          pkgs.croc
        ];
        shellAliases = {
          rsync = "rsync -vrPlu";
        };
      };
    };
  };
}
