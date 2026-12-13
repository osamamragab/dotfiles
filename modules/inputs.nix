{inputs, ...}: {
  imports = [inputs.flake-file.flakeModules.default];

  flake.inputs = inputs;

  flake-file = {
    description = "Osama's NixOS configuration";
    prune-lock.enable = true;
    auto-follow.enable = true;
    formatter = pkgs: pkgs.alejandra;
    outputs = "dendritic";
    inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
      gen.url = "github:sini/gen";
      den.url = "github:denful/den";
      flake-file.url = "github:denful/flake-file";
      import-tree.url = "github:denful/import-tree";
      flake-parts.url = "github:hercules-ci/flake-parts";
      home-manager.url = "github:nix-community/home-manager/release-26.11";
    };
  };
}
