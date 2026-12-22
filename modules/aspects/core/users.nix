{den, ...}: {
  den.aspects.core.users = {
    nixos = {
      pkgs,
      lib,
      host,
      config,
      ...
    }: let
      hasSops = host.hasAspect den.aspects.core.sops;
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      sops.secrets = lib.mkIf hasSops (
        host.users
        |> lib.mapAttrs' (_: u:
          lib.nameValuePair "users_${u.userName}_password_hash" {
            key = "users/${u.userName}/password_hash";
            neededForUsers = true;
          })
      );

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
          hashedPasswordFile = lib.mkIf hasSops config.sops.secrets."users_${name}_password_hash".path;
        });
      };
    };
  };
}
