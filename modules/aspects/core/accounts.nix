{
  den.aspects.core.accounts = {
    homeManager = {
      config,
      lib,
      user,
      ...
    }: let
      identity = user.identity;
      passBin = lib.getExe config.programs.password-store.package;
    in {
      accounts.email = {
        maildirBasePath = "${config.xdg.dataHome}/mail";
        accounts =
          identity.accounts
          |> lib.mapAttrs (_: account: {
            inherit (account) address flavor primary;
            realName = identity.name;
            userName = account.address;
            maildir.path = account.address;
            passwordCommand = "${passBin} mail/${account.address} | sed 1q";
            gpg = lib.mkIf (identity.gpgKey != null) {
              key = identity.gpgKey;
              signByDefault = true;
              encryptByDefault = false;
            };
            signature = {
              text = identity.name;
              htmlFormat = false;
              showSignature = "append";
              delimiter = ''
                --
              '';
            };
            imap = {
              host =
                if account.flavor == "gmail.com"
                then "imap.gmail.com"
                else
                  account.address
                  |> lib.splitString "@"
                  |> lib.last;
              port = 993;
              tls = {
                enable = true;
                useStartTls = false; # IMAPS, not STARTTLS
              };
            };
            smtp = {
              host =
                if account.flavor == "gmail.com"
                then "smtp.gmail.com"
                else
                  account.address
                  |> lib.splitString "@"
                  |> lib.last;
              port = 465;
              tls = {
                enable = true;
                useStartTls = false; # smtps, not STARTTLS
              };
            };
          });
      };
    };
  };
}
