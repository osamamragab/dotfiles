;;; -*- lexical-binding: t; -*-

(use-package paren
  :ensure nil
  :init
  (setopt show-paren-delay 0
    show-paren-when-point-inside-paren t
    show-paren-when-point-in-periphery t))

(use-package diff-mode
  :ensure nil
  :custom
  (diff-refine nil))

(use-package ediff
  :ensure nil
  :custom
  (ediff-auto-refine 'nix)
  (ediff-window-setup-function 'ediff-setup-windows-plain)
  (ediff-split-window-function 'split-window-horizontally))

(use-package nix-mode)

(use-package zig-mode
  :mode (("\\.zig\\'" . zig-mode)
          ("\\.zon\\'" . zig-mode)))

(use-package python
  :ensure nil
  :custom
  (python-indent-guess-indent-offset nil)
  (python-indent-offset 4))

(use-package dart-mode
  :mode "\\.dart\\'")

(use-package svelte-mode
  :mode "\\.svelte\\'")

(use-package markdown-mode
  :mode (("\\.md\\'" . markdown-mode)
          ("\\.markdown\\'" . markdown-mode)
          ("README\\.md\\'" . gfm-mode)))


(provide 'config/modes)
