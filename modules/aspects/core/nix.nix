{inputs, ...}: let
  stateVersion = "26.11";
  nixConfig = {
    experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    extra-substituters = ["https://nix-community.cachix.org"];
    extra-trusted-public-keys = ["nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="];
  };
in {
  flake-file = {
    inputs = {
      nur.url = "github:nix-community/NUR";
      nix-index-database.url = "github:nix-community/nix-index-database";
    };
    nixConfig =
      nixConfig
      // {
        abort-on-warn = true;
        accept-flake-config = true;
        allow-import-from-derivation = false;
      };
  };

  den.aspects.core.nix = {
    nixos = {lib, ...}: {
      imports = [
        inputs.nur.modules.nixos.default
        inputs.nix-index-database.nixosModules.default
      ];

      system.stateVersion = lib.mkDefault stateVersion;
      nixpkgs.config.allowUnfree = true;

      nix = {
        checkConfig = true;
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
        settings =
          nixConfig
          // {
            trusted-users = ["root" "@wheel"];
            cores = 0; # use all cores
            max-jobs = "auto";
            http-connections = 25;
            max-substitution-jobs = 16;
            sandbox = true;
            substitute = true;
            keep-outputs = true;
            keep-derivations = true;
            auto-optimise-store = true;
            use-xdg-base-directories = true;
          };
      };

      programs.nix-ld.enable = true;
      programs.nix-index.enable = true;
      programs.nix-index-database = {
        enable = true;
        comma.enable = true;
      };

      home-manager = {
        useGlobalPkgs = lib.mkDefault true;
        useUserPackages = lib.mkDefault true;
      };
    };

    homeManager = {lib, ...}: {
      home.stateVersion = lib.mkDefault stateVersion;
    };
  };
}
