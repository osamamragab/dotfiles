{
  den.aspects.dev = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.programs.git;
      primaryAccount =
        config.accounts.email.accounts
        |> lib.attrValues
        |> lib.findFirst (acc: acc.primary == true) null;
    in {
      programs.git = {
        enable = true;
        ignores = [
          "/node_modules/"
          "/__pycache__/"
          "/zig-out/"
          "/.zig-cache/"
          "/target/"
          "/wheels/"
          "/.venv/"
          "/.direnv/"
          "*.py[oc]"
          "*.egg-info"
        ];
        settings = {
          init = {
            defaultBranch = "main";
          };
          core = {
            editor = lib.toString config.home.sessionVariables.EDITOR;
            pager = lib.getExe config.programs.delta.package;
          };
          user = lib.mkIf (primaryAccount != null) {
            name = primaryAccount.realName;
            email = primaryAccount.address;
            signingKey = primaryAccount.gpg.key;
          };
          gpg = {
            format = "openpgp";
            openpgp.program = lib.getExe config.programs.gpg.package;
            x509.program = lib.getExe' config.programs.gpg.package "gpgsm";
            ssh.program = lib.toString (
              pkgs.writeShellScript "ssh-signkey" ''
                # A workaround to stop git from being annoying when using ssh signing keys.
                # By default, git uses ssh-keygen to sign commits. ssh-keygen does not honor
                # AddKeysToAgent in ssh config. So here you go.

                set -eu

                while getopts "Y:n:f:" opt; do
                  case "$opt" in
                    f)
                      key="''${OPTARG%.pub}"
                      ssh-add -T "$key.pub" 2>&- || ssh-add "$key"
                    ;;
                    *) ;;
                  esac
                done

                exec ssh-keygen "$@"
              ''
            );
          };
          commit = {
            gpgSign = true;
          };
          push = {
            default = "simple";
            autoSetupRemote = true;
            gpgSign = "if-asked";
          };
          tag = {
            gpgSign = true;
          };
          pull = {
            rebase = true;
          };
          rebase = {
            autoStash = true;
          };
          rerere = {
            enabled = true;
          };
          receive = {
            advertisePushOptions = true;
          };
          alias = {
            co = "checkout";
            cm = "commit -m";
            st = "status -sb";
            br = "branch";
            cl = "clone";
            dt = "difftool";
            wt = "worktree";
            ls = "ls-files";
            tree = "ls-tree --full-tree -r HEAD";
            logg = "log --oneline --graph --decorate";
            undo = "reset --soft HEAD^";
            root = "rev-parse --show-toplevel";
          };
        };
        lfs = {
          enable = true;
          skipSmudge = false;
        };
      };

      home.shellAliases = lib.mkIf cfg.enable {
        g = "git";
        gst = "git status -sb";
        gph = "git push";
        gpl = "git pull";
        gdf = "git diff";
      };

      home.packages = lib.mkIf cfg.enable [
        pkgs.git-bug
        (pkgs.writeShellApplication {
          name = "gac";
          runtimeInputs = [
            cfg.package
            pkgs.coreutils
          ];
          text = ''
            if [ "$#" -lt 2 ]; then
              printf 'usage:\n\t%s files... message\n' "$(basename "$0")" >&2
              exit 1
            fi
            msg="''${!#}"
            files=("''${@:1:$#-1}")
            git add -- "''${files[@]}" && git commit -m "$msg"
          '';
        })
      ];
    };
  };
}
