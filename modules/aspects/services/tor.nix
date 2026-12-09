{
  den.aspects.services.tor = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      sops.secrets.services_tor_bridges = {
        key = "services/tor/bridges";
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
            addr = "0.0.0.0";
            port = 9050;
          };
        };
        settings = {
          ClientTransportPlugin = "obfs4 exec ${lib.getExe' pkgs.obfs4 "lyrebird"}";
          "%include" = [config.sops.secrets.services_tor_bridges.path];
        };
      };

      systemd.services.tor.serviceConfig.BindReadOnlyPaths = config.services.tor.settings."%include";
    };
  };
}
