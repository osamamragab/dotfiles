{inputs, ...}: {
  flake-file.inputs.emacs-overlay.url = "github:nix-community/emacs-overlay";

  den.aspects.applications.dev.editors.emacs = {
    nixos = {
      nixpkgs.overlays = [inputs.emacs-overlay.overlays.default];
    };

    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.programs.emacs;
      scfg = config.services.emacs;
      configPath = ./emacs;
    in {
      programs.emacs = {
        enable = true;
        package = pkgs.emacsWithPackagesFromUsePackage {
          package = pkgs.emacs-unstable-pgtk;
          config = configPath + "/init.el";
          alwaysEnsure = true;
          extraEmacsPackages = epkgs: [
            epkgs.treesit-grammars.with-all-grammars
          ];
        };
      };

      services.emacs = {
        enable = cfg.enable;
        package = cfg.package;
        defaultEditor = lib.mkDefault true;
        client = {
          enable = true;
          arguments = [
            "-c"
            "-n"
            "-a"
            "emacs"
          ];
        };
        socketActivation.enable = false;
        startWithUserSession = !config.services.emacs.socketActivation.enable;
      };

      home = {
        packages = [
          pkgs.shellcheck
          (pkgs.aspellWithDicts (d: [d.en]))

          # dirvish previews
          pkgs.vips
          pkgs.p7zip
          pkgs.libtool
          pkgs.mediainfo
          pkgs.imagemagick
          pkgs.poppler-utils
          pkgs.epub-thumbnailer
          pkgs.ffmpegthumbnailer
        ];
        shellAliases =
          {
            emacs = "emacsclient -cna emacs";
          }
          // lib.optionalAttrs scfg.defaultEditor {
            e = "emacs";
          };
        file.".config/emacs" = lib.mkIf cfg.enable {
          source = configPath;
          recursive = true;
        };
      };

      xdg.mimeApps.defaultApplications = lib.mkIf (cfg.enable && scfg.defaultEditor) (
        lib.genAttrs [
          "text/plain"
          "text/x-c"
          "text/x-shellscript"
        ] (_: ["emacsclient.desktop"])
      );
    };
  };
}
