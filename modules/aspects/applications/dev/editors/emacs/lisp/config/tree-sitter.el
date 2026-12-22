;;; tree-sitter.el --- Tree-sitter configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Tree-sitter grammars and tree-sitter major modes.

;;; Code:

(use-package treesit
  :demand t
  :ensure nil
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'always)
  :config
  (dolist (e '(("\\.nix\\'" . nix-ts-mode)
                ("\\.svelte\\'" . svelte-ts-mode)))
    (add-to-list 'auto-mode-alist e)))

(provide 'config/tree-sitter)
;;; tree-sitter.el ends here
