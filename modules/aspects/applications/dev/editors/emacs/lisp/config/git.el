;;; git.el --- Git and Magit configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Configuration for Magit, Forge, git-gutter, and git-modes.

;;; Code:

;; satisfy the byte-compiler
(defvar magit-log-mode-map)
(defvar magit-diff-mode-map)
(defvar magit-status-mode-map)

(use-package magit
  :hook (git-commit-mode . evil-insert-state)
  :commands (magit-status
              magit-git-current-branch
              magit-display-buffer-fullframe-status-v1
              magit-restore-window-configuration
              magit-push)
  :bind (:map magit-status-mode-map
          ("p" . magit-push)
          ("SPC" . nil)
          :map magit-log-mode-map
          ("SPC" . nil)
          :map magit-diff-mode-map
          ("SPC" . nil))
  :custom
  (magit-diff-refine-hunk 'all)
  (magit-diff-refine-ignore-whitespace t)
  (magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1)
  (magit-bury-buffer-function #'magit-restore-window-configuration))

(use-package magit-section)

(use-package forge
  :commands forge-dispatch)

(use-package git-gutter
  :commands (global-git-gutter-mode)
  :init
  (global-git-gutter-mode 1)
  :custom
  (git-gutter:update-interval 0.2))

(use-package git-gutter-fringe
  :after git-gutter
  :demand t
  :config
  (define-fringe-bitmap 'git-gutter-fr:added [224] nil nil '(center repeated))
  (define-fringe-bitmap 'git-gutter-fr:modified [224] nil nil '(center repeated))
  (define-fringe-bitmap 'git-gutter-fr:deleted [128 192 224 240] nil nil 'bottom))

(use-package git-modes
  :mode (("/\\.gitignore\\'" . gitignore-mode)
          ("/\\.gitconfig\\'" . gitconfig-mode)
          ("/\\.gitattributes\\'" . gitattributes-mode)))

(provide 'config/git)
;;; git.el ends here
