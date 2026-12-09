{
  den.aspects.applications.dev.networking.wireshark = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      programs.wireshark = {
        enable = true;
        package = pkgs.wireshark;
      };

      users.groups.wireshark.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };

    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.termshark
      ];
    };
  };
}
