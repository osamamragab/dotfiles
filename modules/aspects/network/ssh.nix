{
  lib,
  den,
  ...
}: {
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
    }: {
      services.openssh = {
        enable = true;
        openFirewall = lib.mkDefault false;
        enableRecommendedAlgorithms = true;
        settings = {
          PubkeyAuthentication = true;
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = host.users |> lib.mapAttrsToList (_: u: u.userName);
          MaxAuthTries = 3;
          PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
          PerSourcePenaltyExemptList =
            [
              "127.0.0.0/8"
              "::1"
              "10.0.0.0/8"
              "172.16.0.0/12"
              "192.168.0.0/16"
              "100.64.0.0/10"
              "fc00::/7"
            ]
            |> lib.concatStringsSep ",";
        };
      };
    };

    homeManager = {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings = {
          "*" = {
            IdentitiesOnly = true;
            ForwardAgent = false;
            AddKeysToAgent = "yes";
            Compression = false;
            ServerAliveInterval = 0;
            ServerAliveCountMax = 3;
            HashKnownHosts = false;
            UserKnownHostsFile = "~/.ssh/known_hosts";
            ControlMaster = "no";
            ControlPath = "~/.ssh/master-%r@%n:%p";
            ControlPersist = "no";
          };
        };
      };
    };
  };
}
