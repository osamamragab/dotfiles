{
  den.aspects.network.tailscale = {
    nixos = {
      lib,
      config,
      ...
    }: {
      sops.secrets.tailscale_tailnet_domain = {
        sopsFile = ../../../secrets/services/tailscale.yaml;
        key = "tailnet_domain";
        mode = "0400";
      };

      services.tailscale.enable = true;

      systemd.services.tailscaled.serviceConfig = {
        Restart = "always";
        Environment = lib.optional config.networking.nftables.enable "TS_DEBUG_FIREWALL_MODE=nftables";
      };

      networking.firewall = {
        trustedInterfaces = [config.services.tailscale.interfaceName];
        allowedUDPPorts = [config.services.tailscale.port];
      };
    };
  };
}
