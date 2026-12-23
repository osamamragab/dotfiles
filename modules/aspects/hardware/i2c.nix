{
  den.aspects.hardware.i2c = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      hardware.i2c = {
        enable = true;
        group = "i2c";
      };

      users.groups.i2c.members = host.users |> lib.mapAttrsToList (_: u: u.userName);

      environment.systemPackages = [
        pkgs.i2c-tools
      ];
    };
  };
}
