{inputs, ...}: {
  flake-file.inputs.disko.url = "github:nix-community/disko";

  den.aspects.disk.disko = {
    nixos = {
      imports = [inputs.disko.nixosModules.disko];
    };
  };
}
