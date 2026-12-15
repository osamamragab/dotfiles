{
  den.aspects.applications.security.gnome-keyring = {
    nixos = {
      services.gnome.gnome-keyring.enable = true;
    };

    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: {
      services.gnome-keyring = {
        enable = true;
        components = [];
      };

      services.gpg-agent.pinentry = lib.mkIf config.services.gpg-agent.enable {
        package = pkgs.pinentry-gnome3;
        program = "pinentry-gnome3";
      };

      home.packages = [
        pkgs.gcr_4 # required by pkgs.pinentry-gnome3
      ];
    };
  };
}
