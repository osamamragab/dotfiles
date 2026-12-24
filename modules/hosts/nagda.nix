{den, ...}: {
  den.hosts.nagda = {
    class = "nixos";
    system = "x86_64-linux";
    users.x = {};
  };

  den.aspects.nagda = {
    includes = with den.aspects; [
      roles.live
    ];

    excludes = with den.aspects; [
      core.sops
      core.users.password
      network.tailscale
      services.miniflux.fever-authinfo
    ];

    nixos = {
      lib,
      modulesPath,
      ...
    }: {
      imports = [
        (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
      ];

      isoImage = {
        edition = "nagda";
        squashfsCompression = "zstd -Xcompression-level 3";
      };

      users = {
        mutableUsers = lib.mkForce true;
        users.x.initialPassword = "x";
      };

      services.getty.autologinUser = lib.mkForce "x";

      networking.firewall.enable = lib.mkForce false;
      security.sudo.wheelNeedsPassword = lib.mkForce false;
    };
  };
}
