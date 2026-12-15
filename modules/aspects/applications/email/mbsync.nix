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
        email.accounts
        |> lib.mapAttrsToList (_: account: lib.escapeShellArg account.maildir.absPath)
        |> lib.concatStringsSep " ";
      lockFile = "${config.xdg.cacheHome}/mailsync.lock";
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
          runtimeInputs = [cfg.package pkgs.coreutils pkgs.util-linux];
          text = ''
            ${lib.optionalString (mailDirPaths != "") "mkdir -p ${mailDirPaths}"}
            mkdir -p ${lib.escapeShellArg (lib.dirOf lockFile)}
            exec flock -n ${lib.escapeShellArg lockFile} mbsync -aV
          '';
        })
      ];
    };
  };
}
