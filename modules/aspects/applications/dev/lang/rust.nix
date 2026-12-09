{
  den.aspects.applications.dev.lang.rust = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home = {
        packages = [
          pkgs.rustup
        ];
        sessionVariables = {
          CARGO_HOME = "${config.xdg.dataHome}/cargo";
          RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
        };
      };
    };
  };
}
