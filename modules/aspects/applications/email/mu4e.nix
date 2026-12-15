{den,...}:{
  den.aspects.applications.email.mu4e = {
    includes = [den.aspects.applications.email.mbsync];

    homeManager = {
      config,
      lib,
      user,
      ...
    }: let
      accounts = user.identity.accounts;
      email = config.accounts.email;
      quote = lib.toJSON;
      passBin = lib.getExe config.programs.password-store.package;
      accountNames =
        (accounts
          |> lib.attrNames
          |> lib.filter (name: accounts.${name}.primary or false))
        ++ (accounts
          |> lib.attrNames
          |> lib.filter (name: !(accounts.${name}.primary or false)));
      smtpHostOf = name:
        if accounts.${name}.flavor == "gmail.com"
        then "smtp.gmail.com"
        else
          accounts.${name}.address
          |> lib.splitString "@"
          |> lib.last;
      context = name: account: let
        a = email.accounts.${name};
        gmail = account.flavor == "gmail.com";
        folder = f: "/${a.maildir.path}/${f}";
        sent =
          if gmail
          then folder "[Gmail]/Sent Mail"
          else folder "Sent";
        drafts =
          if gmail
          then folder "[Gmail]/Drafts"
          else folder "Drafts";
        trash =
          if gmail
          then folder "[Gmail]/Trash"
          else folder "Trash";
      in ''
        (make-mu4e-context
         :name ${quote name}
         :match-func
         (lambda (msg)
           (when msg
             (string-prefix-p ${quote "/${a.maildir.path}/"}
               (or (mu4e-message-field msg :maildir) ""))))
         :vars
         '((user-mail-address . ${quote a.address})
           (user-full-name . ${quote a.realName})
           (mu4e-user-mail-address-list . (${quote a.address}))
           (mu4e-sent-folder . ${quote sent})
           (mu4e-drafts-folder . ${quote drafts})
           (mu4e-trash-folder . ${quote trash})
           (mu4e-compose-signature . ${quote "\n\n- ${a.realName}"})
           (smtpmail-smtp-server . ${quote (smtpHostOf name)})
           (smtpmail-smtp-service . 465)
           (smtpmail-stream-type . ssl)
           (smtpmail-smtp-user . ${quote a.address})))
      '';
    in
      lib.mkIf (accounts != {} && config.programs.emacs.enable) {
        programs.mu.enable = true;

        programs.emacs.extraPackages = epkgs: [epkgs.mu4e];

        xdg.configFile."emacs/lisp/config/mu4e.el".text = ''
          ;;; -*- lexical-binding: t; -*-

          (require 'auth-source)

          (defvar my/mail-pass-accounts '(${
            accountNames
            |> lib.map (name: "(${quote email.accounts.${name}.address} ${quote (smtpHostOf name)})")
            |> lib.concatStringsSep " "
          }))

          (defun my/mail-pass--entry (spec)
            "Return the pass entry for SPEC, or nil when it is not a configured account."
            (let ((user (plist-get spec :user))
                  (host (plist-get spec :host)))
              (when (and (stringp user)
                         (stringp host)
                         (member (list user host) my/mail-pass-accounts))
                (concat "mail/" user))))

          (defun my/mail-pass-search (&rest spec)
            "auth-source backend that reads mail passwords from pass."
            (let ((entry (my/mail-pass--entry spec)))
              (when entry
                (let ((secret (ignore-errors
                                (car (process-lines ${quote passBin} "show" entry)))))
                  (when (and (stringp secret) (not (string= secret "")))
                    (list (list :host (plist-get spec :host)
                                :port (plist-get spec :port)
                                :user (plist-get spec :user)
                                :secret secret)))))))

          (defun my/mail-pass-backend (entry)
            "Turn the `pass-mail' entry in `auth-sources' into a backend."
            (when (eq entry 'pass-mail)
              (auth-source-backend
               :source "pass"
               :type 'pass-mail
               :search-function #'my/mail-pass-search)))

          (add-hook 'auth-source-backend-parser-functions #'my/mail-pass-backend)
          (add-to-list 'auth-sources 'pass-mail)

          (when (require 'mu4e nil t)
            (setq mu4e-maildir ${quote email.maildirBasePath}
                  mu4e-get-mail-command "mailsync"
                  mu4e-update-interval nil
                  mu4e-change-filenames-when-moving t
                  message-send-mail-function 'smtpmail-send-it
                  mu4e-context-policy 'pick-first
                  mu4e-compose-context-policy 'ask-if-none
                  mu4e-contexts (list ${
            accountNames
            |> lib.map (name: context name accounts.${name})
            |> lib.concatStringsSep " "
          })))
        '';
      };
  };
}
