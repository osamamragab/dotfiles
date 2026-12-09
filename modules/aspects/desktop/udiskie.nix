{
  den.aspects.desktop.udiskie = {
    nixos = {
      services.udisks2.enable = true;
    };

    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: {
      services.udiskie = {
        enable = true;
        settings = {
          program_options = {
            tray = "auto";
            notify = true;
            file_manager = lib.getExe' pkgs.xdg-utils "xdg-open";
            terminal =
              if config.xdg.terminal-exec.enable
              then lib.getExe config.xdg.terminal-exec.package
              else config.home.sessionVariables.TERMINAL or null;
          };
        };
      };
    };
  };
}
