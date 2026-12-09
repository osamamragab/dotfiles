{
  den.aspects.applications.security.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        openssl
        hashcat
        signify
        minisign
        firejail
        bubblewrap
      ];
    };
  };
}
