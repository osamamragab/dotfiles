{
  den.aspects.applications.dev.editors.neovim = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.programs.neovim;
    in {
      programs.neovim = {
        enable = true;
        defaultEditor = lib.mkDefault false;
        waylandSupport = pkgs.stdenv.hostPlatform.isLinux;
        vimAlias = true;
        vimdiffAlias = true;
        withRuby = false;
        withPerl = false;
        withNodeJs = false;
        withPython3 = false;
      };

      home.shellAliases = {
        vi = "nvim --noplugin";
      };

      xdg = {
        configFile."nvim" = {
          source = ./neovim;
          recursive = true;
        };
        mimeApps.defaultApplications = lib.mkIf cfg.defaultEditor (
          lib.genAttrs [
            "text/plain"
            "text/x-c"
            "text/x-shellscript"
          ] (_: ["nvim.desktop"])
        );
      };
    };
  };
}
