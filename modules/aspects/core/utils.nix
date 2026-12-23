{
  den.aspects.core.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.coreutils
        pkgs.findutils
        pkgs.util-linux
        pkgs.git
        pkgs.nvi
        pkgs.file
        pkgs.tree
        pkgs.which
        pkgs.gawk
        pkgs.gnused
        pkgs.gnutar
        pkgs.bc
        pkgs.lsof
        pkgs.lshw
        pkgs.btop
        pkgs.iotop
        pkgs.iftop
        pkgs.strace
        pkgs.ltrace
        pkgs.hwinfo
        pkgs.psmisc
        pkgs.pciutils
        pkgs.usbutils
        pkgs.dmidecode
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
