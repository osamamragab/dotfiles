{
  den.aspects.network.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.lsof
        pkgs.curl
        pkgs.wget
        pkgs.rsync
        pkgs.nmap
        pkgs.netcat
        pkgs.tcpdump
        pkgs.ethtool
        pkgs.bind
        pkgs.inetutils
        pkgs.traceroute
        pkgs.sshfs-fuse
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
