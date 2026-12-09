{
  perSystem = {pkgs, ...}: {
    formatter = pkgs.alejandra;
    devShells.default = pkgs.mkShell {
      packages = [
        pkgs.git
        pkgs.nix
        pkgs.nixos-rebuild
        pkgs.home-manager
        pkgs.sops
        pkgs.nixd
        pkgs.alejandra
      ];
    };
  };
}
