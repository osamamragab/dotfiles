{
  den.aspects.applications.shell.bat = {
    homeManager = {
      programs.bat = {
        enable = true;
        config = {
          map-syntax = [
            "*.hurl:HTTP Request and Response"
          ];
        };
      };
    };
  };
}
