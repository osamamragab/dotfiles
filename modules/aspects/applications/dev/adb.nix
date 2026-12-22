{
  den.aspects.applications.dev.adb = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      environment.systemPackages = [
        pkgs.android-tools
        pkgs.android-file-transfer
      ];

      users.groups.adbusers.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };
  };
}
