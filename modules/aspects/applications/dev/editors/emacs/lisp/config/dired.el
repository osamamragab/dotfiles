;;; dired.el --- Dired and file browsing configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Dired, Dirvish, and perspective configuration.

;;; Code:

(use-package perspective
  :bind
  ("C-x C-b" . persp-list-buffers)
  :custom
  (persp-mode-prefix-key (kbd "C-c C-p"))
  :demand t
  :config
  (persp-mode 1))

(use-package dired
  :ensure nil
  :hook
  (dired-mode . auto-revert-mode)
  :custom
  (dired-listing-switches "-lAh --group-directories-first --no-group")
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-auto-revert-buffer t))

(use-package dirvish
  :demand t
  :custom
  (dirvish-attributes '(nerd-icons subtree-state file-size))
  (dirvish-use-mode-line nil)
  (dirvish-use-header-line t)
  (dirvish-header-line-format '(:left (path) :right (free-space)))
  (dirvish-hide-details '(dirvish))
  (dirvish-reuse-session 'open)
  (dirvish-preview-dispatchers '(image gif video audio epub archive pdf))
  :config
  (dirvish-override-dired-mode 1))

(provide 'config/dired)
;;; dired.el ends here
