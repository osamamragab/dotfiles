{
  den.aspects.applications.email.mbsync = {
    homeManager = {
      pkgs,
      lib,
      user,
      config,
      ...
    }: {
      programs.mbsync.enable = true;

      accounts.email.accounts =
        user.identity.accounts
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
          runtimeInputs = [
            config.programs.mbsync.package
            pkgs.coreutils
            pkgs.util-linux
          ];
          text = let
            mailDirPaths =
              config.accounts.email.accounts
              |> lib.mapAttrsToList (_: account: lib.escapeShellArg account.maildir.absPath)
              |> lib.concatStringsSep " ";
            lockFile = "${config.xdg.cacheHome}/mailsync.lock";
          in ''
            ${lib.optionalString (mailDirPaths != "") "mkdir -p ${mailDirPaths}"}
            mkdir -p ${lib.escapeShellArg (lib.dirOf lockFile)}
            [ "$#" -eq 0 ] && exec flock -n ${lib.escapeShellArg lockFile} mbsync -aV
            exec flock -w 60 ${lib.escapeShellArg lockFile} mbsync "$@"
          '';
        })
      ];
    };
  };
}
