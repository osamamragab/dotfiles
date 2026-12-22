{
  inputs,
  den,
  ...
}: {
  flake-file.inputs.emacs-overlay.url = "github:nix-community/emacs-overlay";

  den.aspects.applications.dev.editors.emacs = {
    includes = [den.aspects.services.miniflux.fever-authinfo];

    nixos = {
      nixpkgs.overlays = [inputs.emacs-overlay.overlays.default];
    };

    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      configPath = ./emacs;
    in {
      programs.emacs = {
        enable = true;
        package = pkgs.emacsWithPackagesFromUsePackage {
          package = pkgs.emacs-pgtk;
          config =
            configPath
            |> lib.filesystem.listFilesRecursive
            |> lib.filter (f: lib.toString f |> lib.hasSuffix ".el")
            |> lib.concatMapStringsSep "\n" lib.readFile;
          # make lsp-mode use plists.
          override = _: epkgs:
            lib.genAttrs [
              "lsp-mode"
              "lsp-ui"
              "lsp-dart"
              "lsp-treemacs"
              "dap-mode"
            ] (name:
              epkgs.${name}.overrideAttrs (old: {
                env =
                  (old.env or {})
                  // {
                    LSP_USE_PLISTS = "true";
                  };
              }));
          alwaysEnsure = true;
          extraEmacsPackages = epkgs: [
            epkgs.treesit-grammars.with-all-grammars
          ];
        };
      };

      services.emacs = {
        enable = true;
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
        shellAliases = {
          e = "emacs";
          emacs = "emacsclient -cna emacs";
        };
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
      };

      xdg = {
        configFile."emacs" = {
          source = configPath;
          recursive = true;
        };
        mimeApps.defaultApplications = lib.genAttrs [
          "text/plain"
          "text/x-c"
          "text/x-shellscript"
        ] (_: ["emacsclient.desktop"]);
      };
    };
  };
}
