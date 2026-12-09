{
  den.aspects.network.tailscale = {
    nixos = {
      lib,
      config,
      ...
    }: {
      services.tailscale.enable = true;

      systemd.services.tailscaled.serviceConfig = {
        Restart = "always";
        Environment = lib.optional (config.networking.nftables.enable) "TS_DEBUG_FIREWALL_MODE=nftables";
      };

      networking.firewall = {
        trustedInterfaces = [config.services.tailscale.interfaceName];
        allowedUDPPorts = [config.services.tailscale.port];
      };
    };
  };
}
