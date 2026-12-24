;;; format.el --- Formatting and indentation configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Indentation defaults and automatic formatting with Apheleia.

;;; Code:

(setopt truncate-lines t
  indent-tabs-mode nil
  tab-width 4
  tab-always-indent 'complete)
(add-hook 'before-save-hook #'delete-trailing-whitespace)

(use-package apheleia
  :config
  (add-to-list 'apheleia-formatters '(nix-fmt "nix" "fmt" "--" "--"))
  (dolist (entry '((emacs-lisp-mode . lisp-indent)
                    (nix-mode       . nix-fmt)
                    (nix-ts-mode    . nix-fmt)))
    (add-to-list 'apheleia-mode-alist entry)))

(provide 'config/format)
;;; format.el ends here
