{
  den.aspects.applications.security.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.openssl
        pkgs.hashcat
        pkgs.signify
        pkgs.minisign
        pkgs.firejail
        pkgs.bubblewrap
      ];
    };
  };
}
