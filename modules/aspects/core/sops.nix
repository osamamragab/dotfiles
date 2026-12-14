{inputs, ...}: {
  flake-file.inputs.sops-nix.url = "github:Mic92/sops-nix";

  den.aspects.core.sops = {
    nixos = {
      pkgs,
      host,
      ...
    }: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops.defaultSopsFile = ../../../secrets/hosts + "/${host.name}.yaml";

      environment.systemPackages = [
        pkgs.age
        pkgs.sops
        pkgs.ssh-to-age
      ];
    };
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      imports = [inputs.sops-nix.homeManagerModules.sops];

      sops.age = {
        keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        sshKeyPaths = ["${config.home.homeDirectory}/.ssh/id_ed25519"];
      };

      home.packages = [
        pkgs.age
        pkgs.sops
      ];
    };
  };
}
