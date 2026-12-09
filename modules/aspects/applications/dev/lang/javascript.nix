{
  den.aspects.applications.dev.lang.javascript = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home = {
        packages = [
          pkgs.nodejs
          pkgs.pnpm
        ];
        sessionVariables = {
          NODE_REPL_HISTORY = "${config.xdg.stateHome}/node_repl_history";
        };
      };

      programs.npm = {
        enable = true;
        settings = {
          prefix = "${config.xdg.dataHome}/npm";
          cache = "${config.xdg.cacheHome}/npm";
          init-module = "${config.xdg.configHome}/npm/init.js";
          engine-strict = true;
          foreground-scripts = true;
          update-notifier = false;
          fund = false;
        };
      };
    };
  };
}
