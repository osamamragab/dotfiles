{
  den.aspects.core.users = {
    nixos = {
      pkgs,
      lib,
      host,
      config,
      ...
    }: let
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      sops.secrets =
        host.users
        |> lib.mapAttrs' (_: u:
          lib.nameValuePair "users_${u.userName}_password" {
            key = "users/${u.userName}/password";
            neededForUsers = true;
          });

      users = {
        defaultUserShell = lib.mkDefault pkgs.bashInteractive;
        users = lib.genAttrs userNames (name: {
          name = lib.mkDefault name;
          group = name;
          isNormalUser = lib.mkDefault true;
          useDefaultShell = lib.mkDefault true;
          extraGroups = ["wheel"];
          hashedPasswordFile = config.sops.secrets."users_${name}_password".path;
        });
        groups = lib.genAttrs userNames (_: {});
      };
    };
  };
}
