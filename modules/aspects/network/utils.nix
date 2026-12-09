{
  den.aspects.network.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        lsof
        curl
        wget
        rsync
        netcat
        tcpdump
        ethtool
        dnsutils
        inetutils
        traceroute
      ];
    };

    homeManager = {pkgs, ...}: {
      home = {
        packages = with pkgs; [
          croc
        ];
        shellAliases = {
          rsync = "rsync -vrPlu";
        };
      };
    };
  };
}
