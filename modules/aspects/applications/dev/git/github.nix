{
  den.aspects.applications.dev.git.github = {
    homeManager = {
      home.sessionVariables = {
        DO_NOT_TRACK = "true";
        GH_TELEMETRY = "false";
      };

      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
        settings = {
          git_protocol = "ssh";
        };
      };
    };
  };
}
