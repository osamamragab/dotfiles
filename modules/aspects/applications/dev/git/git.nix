{
  den.aspects.applications.dev.git = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      primaryAccount =
        config.accounts.email.accounts
        |> lib.attrValues
        |> lib.findFirst (acc: acc.primary == true) null;
      signingKey =
        if primaryAccount == null
        then null
        else primaryAccount.gpg.key;
      sshSignKeyScript = pkgs.writeShellScript "ssh-signkey" ''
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
      '';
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
          init.defaultBranch = "main";
          core.editor = lib.toString config.home.sessionVariables.EDITOR;
          user = lib.mkIf (primaryAccount != null) (
            {
              name = primaryAccount.realName;
              email = primaryAccount.address;
            }
            // lib.optionalAttrs (signingKey != null) {inherit signingKey;}
          );
          gpg = {
            format = "openpgp";
            openpgp.program = lib.getExe config.programs.gpg.package;
            x509.program = lib.getExe' config.programs.gpg.package "gpgsm";
            ssh.program = lib.toString sshSignKeyScript;
          };
          commit = lib.mkIf (signingKey != null) {gpgSign = true;};
          push =
            {
              default = "simple";
              autoSetupRemote = true;
            }
            // lib.optionalAttrs (signingKey != null) {gpgSign = "if-asked";};
          tag = lib.mkIf (signingKey != null) {gpgSign = true;};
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

      home.shellAliases = {
        g = "git";
        gst = "git status -sb";
        gph = "git push";
        gpl = "git pull";
        gdf = "git diff";
      };

      home.packages = [
        pkgs.git-bug
        (pkgs.writeShellApplication {
          name = "gac";
          runtimeInputs = [
            config.programs.git.package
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
