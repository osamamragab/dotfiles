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

      users.users.x.initialPassword = "x";
      services.getty.autologinUser = lib.mkForce "x";
      security.sudo.wheelNeedsPassword = lib.mkForce false;
    };
  };
}
