{
  den.aspects.applications.dev.lang.go = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home.packages = [
        pkgs.delve
      ];

      programs.go = {
        enable = true;
        telemetry.mode = "off";
        env = {
          GOPATH = ["${config.xdg.dataHome}/go"];
          GOMODCACHE = "${config.xdg.cacheHome}/go/mod";
        };
      };
    };
  };
}
