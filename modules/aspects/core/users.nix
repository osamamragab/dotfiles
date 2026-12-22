{den, ...}: {
  den.aspects.core.users = {
    includes = [den.aspects.core.users.password];

    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: let
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      users = {
        mutableUsers = lib.mkDefault false;
        defaultUserShell = lib.mkDefault pkgs.bashInteractive;
        groups = lib.genAttrs userNames (_: {});
        users = lib.genAttrs userNames (name: {
          name = lib.mkDefault name;
          group = name;
          isNormalUser = lib.mkDefault true;
          useDefaultShell = lib.mkDefault true;
          extraGroups = ["wheel"];
        });
      };
    };

    password = {
      nixos = {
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
            lib.nameValuePair "users_${u.userName}_password_hash" {
              key = "users/${u.userName}/password_hash";
              neededForUsers = true;
            });

        users.users = lib.genAttrs userNames (name: {
          hashedPasswordFile = config.sops.secrets."users_${name}_password_hash".path;
        });
      };
    };
  };
}
