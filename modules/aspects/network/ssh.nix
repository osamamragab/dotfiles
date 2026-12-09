{lib, den, ...}: {
  den.aspects.network.ssh = {
    user = {host, ...}: {
      openssh.authorizedKeys.keys =
        den.hosts
        |> lib.attrValues
        |> lib.concatMap lib.attrValues
        |> lib.filter (h: h.hostName != host.hostName)
        |> lib.concatMap (h: lib.attrValues (h.users or {}))
        |> lib.map (u: u.identity.sshKey or null)
        |> lib.filter (k: k != null);
    };

    nixos = {
      lib,
      host,
      ...
    }: let
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      services.openssh = {
        enable = true;
        openFirewall = lib.mkDefault false;
        enableRecommendedAlgorithms = true;
        settings = {
          PubkeyAuthentication = true;
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = userNames;
          MaxAuthTries = 3;
          PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
        };
      };
    };

    homeManager = {pkgs, ...}: {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings = {
          "*" = {
            ForwardAgent = false;
            AddKeysToAgent = true;
          };
        };
      };

      home.packages = with pkgs; [
        mitmproxy
        bettercap
        speedtest-cli
      ];
    };
  };
}
