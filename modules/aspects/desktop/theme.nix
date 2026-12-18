{inputs, ...}: {
  flake-file.inputs = {
    stylix.url = "github:nix-community/stylix/release-26.11";
    tinted-schemes = {
      url = "github:tinted-theming/schemes";
      flake = false;
    };
  };

  den.aspects.desktop.theme = {
    homeManager = {pkgs, ...}: {
      imports = [inputs.stylix.homeModules.default];

      home.packages = [
        pkgs.dejavu_fonts
        pkgs.liberation_ttf
        pkgs.noto-fonts
        pkgs.noto-fonts-cjk-sans
        pkgs.noto-fonts-cjk-serif
        pkgs.noto-fonts-color-emoji
        pkgs.nerd-fonts.symbols-only
      ];

      home.pointerCursor.enable = true;
      gtk.enable = true;
      qt.enable = true;

      stylix = {
        enable = true;
        autoEnable = true;
        overlays.enable = false;
        polarity = "dark";
        base16Scheme = "${inputs.tinted-schemes}/base16/nord.yaml";
        image = ../../../assets/wallpaper.png;
        imageScalingMode = "stretch";
        fonts = {
          sizes = {
            popups = 11;
            desktop = 11;
            terminal = 13;
            applications = 12;
          };
          serif = {
            package = pkgs.iosevka-bin.override {variant = "Etoile";};
            name = "Iosevka Etoile";
          };
          sansSerif = {
            package = pkgs.iosevka-bin.override {variant = "Aile";};
            name = "Iosevka Aile";
          };
          monospace = {
            package = pkgs.iosevka-bin;
            name = "Iosevka";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
        };
        icons = {
          enable = true;
          package = pkgs.nordzy-icon-theme;
          dark = "Nordzy-dark";
          light = "Nordzy";
        };
        cursor = {
          package = pkgs.nordzy-cursor-theme;
          name = "Nordzy-cursors";
          size = 24;
        };
        opacity = {
          popups = 0.95;
          desktop = 1.0;
          terminal = 0.95;
          applications = 1.0;
        };
        targets = {
          emacs.enable = false;
          neovim.enable = false;
        };
      };

      fonts.fontconfig = {
        enable = true;
        configFile = {
          css-aliases = {
            enable = true;
            priority = 90;
            settings = {
              description = "Set CSS font aliases";
              alias = [
                {
                  family = "ui-monospace";
                  default.family = "monospace";
                }
                {
                  family = "system-ui";
                  default.family = "sans-serif";
                }
                {
                  family = "-apple-system";
                  default.family = "sans-serif";
                }
                {
                  family = "BlinkMacSystemFont";
                  default.family = "sans-serif";
                }
              ];
            };
          };
          noto-arabic = {
            enable = true;
            priority = 90;
            settings = {
              description = "Set Noto font for Arabic";
              match = [
                {
                  "@target" = "pattern";
                  test = [
                    {
                      "@name" = "lang";
                      string = "ar";
                    }
                    {
                      "@name" = "family";
                      string = "sans-serif";
                    }
                  ];
                  edit = {
                    "@name" = "family";
                    "@mode" = "prepend";
                    string = "Noto Kufi Arabic";
                  };
                }
                {
                  "@target" = "pattern";
                  test = [
                    {
                      "@name" = "lang";
                      string = "ar";
                    }
                    {
                      "@name" = "family";
                      string = "serif";
                    }
                  ];
                  edit = {
                    "@name" = "family";
                    "@mode" = "prepend";
                    string = "Noto Naskh Arabic";
                  };
                }
              ];
            };
          };
        };
      };
    };
  };
}
