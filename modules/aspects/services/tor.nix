{
  den.aspects.services.tor = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      sops.secrets.tor_config = {
        sopsFile = ../../../secrets/services/tor.yaml;
        key = "config";
        mode = "0400";
        owner = config.users.users.tor.name;
        group = config.users.users.tor.group;
        restartUnits = [config.systemd.services.tor.name];
      };

      services.tor = {
        enable = true;
        enableGeoIP = false;
        openFirewall = false;
        torsocks.enable = true;
        client = {
          enable = true;
          socksListenAddress = {
            IsolateDestAddr = true;
            addr = "127.0.0.1";
            port = 9050;
          };
        };
        settings = {
          "%include" = [config.sops.secrets.tor_config.path];
          ClientTransportPlugin = "obfs4 exec ${lib.getExe' pkgs.obfs4 "lyrebird"}";
        };
      };

      systemd.services.tor.serviceConfig.BindReadOnlyPaths = config.services.tor.settings."%include";
    };
  };
}
