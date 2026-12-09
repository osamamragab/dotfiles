{
  den.aspects.core.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.coreutils
        pkgs.findutils
        pkgs.git
        pkgs.vis
        pkgs.file
        pkgs.tree
        pkgs.which
        pkgs.gawk
        pkgs.gnused
        pkgs.gnutar
        pkgs.bc
        pkgs.lsof
        pkgs.btop
        pkgs.iotop
        pkgs.iftop
        pkgs.psmisc
        pkgs.pciutils
        pkgs.usbutils
        pkgs.lm_sensors
      ];
    };

    homeManager = {config, ...}: {
      home = {
        shellAliases = {
          bc = "bc -ql";
        };
        sessionVariables = {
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
