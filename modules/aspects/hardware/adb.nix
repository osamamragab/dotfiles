{
  den.aspects.hardware.adb = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      environment.systemPackages = with pkgs; [
        android-tools
        android-file-transfer
      ];

      users.groups.adbusers.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };
  };
}
