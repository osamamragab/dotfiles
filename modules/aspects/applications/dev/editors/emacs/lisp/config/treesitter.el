;;; treesitter.el --- Tree-sitter configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Tree-sitter grammars and tree-sitter major modes.

;;; Code:

(use-package treesit
  :ensure nil
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'always)
  (treesit-language-source-alist
    '((nix      "https://github.com/nix-community/tree-sitter-nix")
       (zig      "https://github.com/tree-sitter-grammars/tree-sitter-zig")
       (svelte   "https://github.com/tree-sitter-grammars/tree-sitter-svelte")
       (markdown "https://github.com/tree-sitter-grammars/tree-sitter-markdown" "split_parser" "tree-sitter-markdown/src"))))

(use-package nix-ts-mode
  :mode "\\.nix\\'")

(use-package zig-ts-mode
  :mode "\\.zig\\'")

(use-package markdown-ts-mode
  :mode "\\.\\(?:md\\|markdown\\)\\'")

(use-package svelte-ts-mode
  :vc (:url "https://github.com/leafOfTree/svelte-ts-mode" :rev :newest)
  :mode "\\.svelte\\'")

(provide 'config/treesitter)
;;; treesitter.el ends here
