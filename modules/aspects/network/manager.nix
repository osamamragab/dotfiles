{
  den.aspects.network.manager = {
    nixos = {
      lib,
      config,
      host,
      ...
    }: {
      networking.networkmanager = {
        enable = true;
        dhcp = "internal";
        dns =
          if config.services.resolved.enable
          then "systemd-resolved"
          else "default";
        settings = {
          connectivity.enabled = false;
        };
      };

      services.resolved.enable = true;

      systemd.services.NetworkManager-wait-online.enable = false;

      users.groups.networkmanager.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };
  };
}
