{
  den.aspects.applications.media.aria2 = {
    homeManager = {
      programs.aria2 = {
        enable = true;
        systemd.enable = false;
        settings = {
          continue = true;
          split = 8;
          max-connection-per-server = 8;
          min-split-size = "5MiB";
        };
      };
    };
  };
}
