{den, ...}: {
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
      mailsyncBin = "${config.home.profileDirectory}/bin/mailsync";
      accountNames =
        (accounts
          |> lib.attrNames
          |> lib.filter (name: accounts.${name}.primary or false))
        ++ (accounts
          |> lib.attrNames
          |> lib.filter (name: !(accounts.${name}.primary or false)));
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
        archive =
          if gmail
          then folder "[Gmail]/All Mail"
          else folder "Archive";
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
           (mu4e-sent-folder . ${quote sent})
           (mu4e-drafts-folder . ${quote drafts})
           (mu4e-trash-folder . ${quote trash})
           (mu4e-refile-folder . ${quote archive})
           (mu4e-sent-messages-behavior . ${
             if gmail
             then "delete"
             else "sent"
           })
           (message-signature . ${
             if a.signature.showSignature == "append" && a.signature.text != ""
             then quote a.signature.text
             else "nil"
           })
           (smtpmail-smtp-server . ${quote a.smtp.host})
           (smtpmail-smtp-service . ${lib.toString a.smtp.port})
           (smtpmail-stream-type . ${
             if a.smtp.tls.useStartTls
             then "starttls"
             else "ssl"
           })
           (smtpmail-smtp-user . ${quote a.address})))
      '';
    in
      lib.mkIf (accounts != {} && config.programs.emacs.enable) {
        programs.mu.enable = true;
        accounts.email.accounts = lib.genAttrs accountNames (_: {mu.enable = true;});

        programs.emacs.extraPackages = epkgs: [epkgs.mu4e];

        xdg.configFile."emacs/lisp/config/mu4e.el".text = ''
          ;;; -*- lexical-binding: t; -*-

          (require 'auth-source)

          ;; (user, smtp host, the account's passwordCommand as one shell command)
          (defvar my/mail-pass-accounts '(${
            accountNames
            |> lib.map (name: let
              a = email.accounts.${name};
              command = lib.concatStringsSep " " a.passwordCommand;
            in "(${quote a.address} ${quote a.smtp.host} ${quote command})")
            |> lib.concatStringsSep " "
          }))

          (defun my/mail-pass--command (user host)
            "Return the password command configured for USER at HOST, or nil."
            (let (found)
              (dolist (spec my/mail-pass-accounts found)
                (when (and (equal (nth 0 spec) user)
                           (equal (nth 1 spec) host))
                  (setq found (nth 2 spec))))))

          (defun my/mail-pass--secret (command)
            "Run COMMAND through a shell and return its first line, or nil."
            (with-temp-buffer
              (when (eq 0 (call-process shell-file-name nil (list t nil) nil
                                        shell-command-switch command))
                (goto-char (point-min))
                (let ((secret (buffer-substring-no-properties
                               (point-min) (line-end-position))))
                  (unless (string= secret "") secret)))))

          (defun my/mail-pass-search (&rest spec)
            "auth-source backend that runs each account's passwordCommand."
            (let ((command (my/mail-pass--command (plist-get spec :user)
                                                  (plist-get spec :host))))
              (when command
                (let ((secret (condition-case nil
                                  (my/mail-pass--secret command)
                                (error
                                 (message "pass: no secret for %s" (plist-get spec :user))
                                 nil))))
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

          ;; lazy: mu4e is autoloaded, so M-x mu4e still works
          (autoload 'mu4e "mu4e" "If mu4e is not running yet, start it." t)

          (with-eval-after-load 'mu4e
            (setq mu4e-get-mail-command ${quote (lib.escapeShellArg mailsyncBin)}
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
