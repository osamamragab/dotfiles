;;; org.el --- Org mode configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Configuration for Org mode, Org-roam, and related packages.

;;; Code:

(use-package org
  :ensure nil
  :hook
  (org-mode . display-line-numbers-mode)
  :custom
  (org-directory "~/src/notes")
  (org-agenda-files (list (expand-file-name "agenda.org" org-directory)))
  (org-log-done 'time)
  (org-refile-targets '((org-agenda-files :maxlevel . 3)))
  (org-refile-use-outline-path 'file)
  (org-outline-path-complete-in-steps nil)
  (org-capture-templates
    `(("t" "Task" entry
        (file+headline ,(expand-file-name "agenda.org" org-directory) "Tasks")
        "* TODO %?\n  %a")
       ("n" "Note" entry
         (file+headline ,(expand-file-name "notes.org" org-directory) "Notes")
         "* %?\n  %U")
       ("l" "Link" entry
         (file+headline ,(expand-file-name "notes.org" org-directory) "Links")
         "* %? :link:\n  %U\n  %a")))
  (org-startup-indented t)
  (org-hide-leading-stars t)
  (org-return-follows-link t)
  (org-edit-src-content-indentation 0)
  :config
  (require 'org-tempo)
  (dolist (entry '(("el" . "src emacs-lisp")
                    ("go" . "src go")
                    ("sh" . "src sh")
                    ("py" . "src python")))
    (add-to-list 'org-structure-template-alist entry))
  (require 'ob-shell)
  (require 'ob-python)
  (require 'ob-C)
  (org-babel-do-load-languages
    'org-babel-load-languages
    '((shell      . t)
       (emacs-lisp . t)
       (python     . t)
       (C          . t))))

(use-package org-modern
  :hook (org-mode . org-modern-mode)
  :init
  (setopt
    org-modern-star 'replace
    org-modern-replace-stars '("●" "○" "◆" "◇" "▸")))

(use-package org-appear
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autolinks t)
  (org-appear-autoemphasis t)
  (org-appear-autosubmarkers t)
  (org-appear-trigger 'always))

(use-package toc-org
  :after org
  :commands toc-org-enable
  :hook
  (org-mode . toc-org-enable))

(use-package hl-todo
  :hook
  ((org-mode . hl-todo-mode)
    (prog-mode . hl-todo-mode)))

(use-package org-download
  :after org
  :hook ((org-mode   . org-download-enable)
          (dired-mode . org-download-enable))
  :config
  (setopt org-download-heading-lvl nil
    org-download-timestamp "%Y%m%d-%H%M%S_"
    org-download-image-dir (expand-file-name "attachments" org-directory)))

(use-package org-roam
  :hook (org-mode . org-roam-db-autosync-mode)
  :commands (org-roam-node-find
			  org-roam-node-insert
			  org-roam-dailies-goto-today
			  org-roam-buffer-toggle
			  org-roam-db-sync
			  org-roam-capture)
  :custom
  (org-roam-directory (expand-file-name "roam" org-directory))
  (org-roam-db-location (expand-file-name "org-roam.db" org-roam-directory))
  (org-roam-completion-everywhere t)
  (org-roam-database-connector 'sqlite-builtin)
  :config
  (unless (file-exists-p org-roam-directory)
	(make-directory org-roam-directory t)))

(use-package org-roam-ui
  :commands (org-roam-ui-mode org-roam-ui-open)
  :after org-roam
  :config
  (setopt org-roam-ui-sync-theme t
    org-roam-ui-follow t
    org-roam-ui-update-on-save t
    org-roam-ui-open-on-start nil))

(use-package ox-typst
  :after org
  :commands (org-export-dispatch)
  :init
  (with-eval-after-load 'org
    (add-to-list 'org-export-backends 'typst)))

(provide 'config/org)
;;; org.el ends here
