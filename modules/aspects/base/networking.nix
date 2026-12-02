{
  lib,
  den,
  ...
}: {
  den.aspects.base = {
    settings.sshKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "SSH public keys authorized for this user";
    };

    user = {host, ...}: {
      openssh.authorizedKeys.keys =
        den.hosts
        |> lib.attrValues
        |> lib.concatMap lib.attrValues
        |> lib.filter (h: h.hostName != host.hostName)
        |> lib.concatMap (h: lib.attrValues (h.users or {}))
        |> lib.concatMap (u: u.settings.base.sshKeys or []);
    };

    nixos = {
      lib,
      config,
      host,
      ...
    }: let
      userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
    in {
      networking = {
        hostName = lib.mkDefault host.name;
        nftables.enable = true;
        networkmanager = {
          enable = true;
          dhcp = "internal";
          dns =
            if config.services.resolved.enable
            then "systemd-resolved"
            else "default";
        };
        wireless = {
          enableHardening = true;
          scanOnLowSignal = true;
        };
        firewall = {
          enable = true;
          logRefusedConnections = true;
          logRefusedPackets = false;
          rejectPackets = false; # drop packets instead of rejecting them
          checkReversePath = "loose";
          trustedInterfaces = lib.optional config.services.tailscale.enable config.services.tailscale.interfaceName;
          allowedUDPPorts = lib.optional config.services.tailscale.enable config.services.tailscale.port;
        };
      };

      systemd.network.wait-online.enable = lib.mkDefault config.boot.initrd.systemd.network.wait-online.enable;

      users.groups.networkmanager.members = lib.optionals config.networking.networkmanager.enable userNames;

      services.resolved.enable = true;
      services.vnstat.enable = true;

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        nssmdns6 = true;
        openFirewall = lib.mkDefault true;
        settings = {
          publish = {
            publish-hinfo = true;
            publish-domain = true;
            publish-addresses = true;
            publish-workstation = true;
          };
        };
      };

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

      services.tailscale.enable = true;
      systemd.services.tailscaled.serviceConfig = {
        Restart = "always";
        Environment = lib.optional (
          config.services.tailscale.enable && config.networking.nftables.enable
        ) "TS_DEBUG_FIREWALL_MODE=nftables";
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

      home = {
        packages = with pkgs; [
          dnsutils
          inetutils
          mitmproxy
          bettercap
          wireshark
          termshark
          netcat-openbsd
          macchanger
          wrk
          nmap
          iperf3
          aircrack-ng
          proxychains-ng
          dnsproxy
          mosh
          tor
          torsocks
          transmission_4
        ];
        shellAliases = {
          mitmproxy = ''mitmproxy --set confdir="$XDG_CONFIG_HOME/mitmproxy"'';
          mitmweb = ''mitmweb --set confdir="$XDG_CONFIG_HOME/mitmproxy"'';
        };
      };
    };
  };
}
