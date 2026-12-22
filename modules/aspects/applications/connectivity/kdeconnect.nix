{
  den.aspects.applications.connectivity.kdeconnect = {
    nixos = {
      networking = {
        firewall = let
          portRange = {
            from = 1714;
            to = 1764;
          };
        in {
          allowedTCPPortRanges = [portRange];
          allowedUDPPortRanges = [portRange];
        };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.kdePackages.krdp
        pkgs.kdePackages.krdc
      ];

      services.kdeconnect = {
        enable = true;
        indicator = true;
      };
    };
  };
}
