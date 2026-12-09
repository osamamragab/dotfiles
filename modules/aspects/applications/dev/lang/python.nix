{
  den.aspects.applications.dev.lang.python = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home = {
        packages = [
          pkgs.uv
          pkgs.ruff
          (pkgs.python3.withPackages (pypkgs: [pypkgs.jedi]))
        ];
        sessionVariables = {
          PYENV_ROOT = "${config.xdg.dataHome}/pyenv";
          PYTHON_HISTORY = "${config.xdg.stateHome}/python_history";
        };
      };

      xdg.configFile."python/pythonrc".text = ''
        #!/usr/bin/env python3
        from os import getenv
        try:
            from jedi.utils import setup_readline
        except ImportError:
            # Fallback to the stdlib readline completer if it is installed.
            # Taken from http://docs.python.org/2/library/rlcompleter.html
            print("Jedi is not installed, falling back to readline")
            try:
                import readline
                import rlcompleter
                readline.parse_and_bind("tab: complete")
                readline.write_history_file = (
                    lambda _: (getenv("XDG_CACHE_HOME") or getenv("HOME", "~") + "/.cache")
                    + "/.python_history"
                )
            except ImportError:
                print("Readline is not installed either. No tab completion is enabled.")
        else:
            setup_readline()
      '';
    };
  };
}
