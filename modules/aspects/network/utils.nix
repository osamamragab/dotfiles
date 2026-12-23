{
  den.aspects.network.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.ethtool
        pkgs.curl
        pkgs.wget
        pkgs.rsync
        pkgs.rclone
        pkgs.dig
        pkgs.inetutils
        pkgs.traceroute
        pkgs.mtr
        pkgs.netcat
        pkgs.nmap
        pkgs.lsof
        pkgs.tcpdump
        pkgs.socat
        pkgs.nfs-utils
        pkgs.cifs-utils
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
