{
  den.aspects.core.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        coreutils
        findutils
        git
        vis
        file
        tree
        which
        gawk
        gnused
        gnutar
        bc
        lsof
        btop
        iotop
        iftop
        psmisc
        pciutils
        usbutils
        lm_sensors
      ];
    };

    homeManager = {
      lib,
      config,
      ...
    }: {
      home = {
        shellAliases = {
          bc = "bc -ql";
        };
        sessionVariables = {
          EDITOR = lib.mkDefault "vis";
          VISUAL = lib.mkDefault "vis";
          WGETRC =
            if config.xdg.enable
            then "${config.xdg.configHome}/wget/wgetrc"
            else "${config.home.homeDirectory}/.wgetrc";
        };
        file.${config.home.sessionVariables.WGETRC}.text = ''
          hsts-file=~/.cache/wget-hsts
        '';
      };
    };
  };
}
