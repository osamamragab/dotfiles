{
  den.aspects.network.avahi = {
    nixos = {
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        nssmdns6 = true;
        openFirewall = true;
        settings = {
          publish = {
            publish-hinfo = true;
            publish-domain = true;
            publish-addresses = true;
            publish-workstation = true;
          };
        };
      };
    };
  };
}
