{
  den.aspects.network.manager = {
    nixos = {
      lib,
      host,
      ...
    }: {
      networking.networkmanager = {
        enable = true;
        dhcp = "internal";
        dns = "systemd-resolved";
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
