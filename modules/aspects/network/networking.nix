{
  den.aspects.network.networking = {
    nixos = {
      lib,
      host,
      ...
    }: {
      boot.kernelModules = [
        "tun"
        "bridge"
        "macvtap"
        "bonding"
      ];

      networking = {
        hostName = host.name;
        hostId = host.name |> lib.hashString "md5" |> lib.substring 0 8;
        useDHCP = false;
        useNetworkd = true;
        dhcpcd.enable = false;
        nftables.enable = true;
        firewall = {
          enable = true;
          allowPing = true;
          rejectPackets = false; # drop packets instead of rejecting them
          logRefusedPackets = false;
          logRefusedConnections = false;
          checkReversePath = "loose";
        };
      };

      systemd.network = {
        enable = true;
        wait-online.enable = false;
      };
    };
  };
}
