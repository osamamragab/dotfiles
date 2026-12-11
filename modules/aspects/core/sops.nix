{inputs, ...}: {
  flake-file.inputs.sops-nix.url = "github:Mic92/sops-nix";

  den.aspects.core.sops = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        defaultSopsFile = ../../../secrets/hosts + "/${host.name}.yaml";
        secrets =
          host.users
          |> lib.mapAttrs' (_: u:
            lib.nameValuePair "users_${u.userName}_password" {
              key = "users/${u.userName}/password";
              neededForUsers = true;
            });
      };

      environment.systemPackages = [
        pkgs.age
        pkgs.sops
        pkgs.ssh-to-age
      ];
    };
    homeManager = {pkgs, ...}: {
      imports = [inputs.sops-nix.homeManagerModules.sops];

      home.packages = [
        pkgs.age
        pkgs.sops
      ];
    };
  };
}
