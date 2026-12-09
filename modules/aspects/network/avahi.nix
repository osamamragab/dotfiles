{
  den.aspects.network.avahi = {
    nixos = {lib, ...}: {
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
    };
  };
}
