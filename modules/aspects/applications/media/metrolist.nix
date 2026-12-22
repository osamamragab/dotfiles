{inputs, ...}: {
  flake-file.inputs.metrolist.url = "github:MetrolistGroup/Metrolist";

  den.aspects.applications.media.metrolist = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        inputs.metrolist.packages.${pkgs.stdenv.system}.default
      ];
    };
  };
}
