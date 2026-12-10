{
  den.aspects.applications.media.printing = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: let
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      services.printing = {
        enable = true;
        drivers = [
          pkgs.gutenprint
          pkgs.hplip
          pkgs.splix
        ];
      };

      users.groups.lp.members = userNames;
      users.groups.lpadmin.members = userNames;
    };
  };
}
