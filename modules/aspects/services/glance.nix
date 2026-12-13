{
  den.aspects.services.glance = {
    nixos = {
      services.glance = {
        enable = true;
        openFirewall = false;
        settings.server = {
          host = "127.0.0.1";
          port = 8080;
        };
      };
    };
  };
}
