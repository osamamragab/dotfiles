{
  den.aspects.applications.email.mbsync = {
    homeManager = {
      pkgs,
      lib,
      user,
      config,
      ...
    }: let
      inherit (config.accounts) email;
      inherit (user.identity) accounts;
      cfg = config.programs.mbsync;
      mailDirPaths =
        accounts
        |> lib.mapAttrsToList (_: account: "'${email.maildirBasePath}/${account.address}'")
        |> lib.concatStringsSep " ";
    in {
      programs.mbsync.enable = true;

      accounts.email.accounts =
        accounts
        |> lib.mapAttrs (_: _: {
          mbsync = {
            enable = true;
            create = "both";
            expunge = "both";
            patterns = ["*"];
            extraConfig = {
              account = {
                AuthMechs = "LOGIN";
              };
              channel = {
                CopyArrivalDate = "yes";
                MaxMessages = 0;
                ExpireUnread = "no";
                SyncState = "*";
              };
              local = {
                Subfolders = "Verbatim";
              };
            };
          };
        });

      home.packages = [
        (pkgs.writeShellApplication {
          name = "mailsync";
          runtimeInputs = [cfg.package];
          text = ''
            ${lib.optionalString (mailDirPaths != "") "mkdir -p ${mailDirPaths}"}

            pidof -sqx mbsync && {
              echo "$(basename "$0"): already running" >&2
              exit 1
            }

            exec mbsync -aV
          '';
        })
      ];
    };
  };
}
