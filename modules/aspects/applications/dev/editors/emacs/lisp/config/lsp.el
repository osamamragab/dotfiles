;;; -*- lexical-binding: t; -*-

(use-package flymake
  :hook (prog-mode . flymake-mode)
  :custom
  (flymake-no-changes-timeout 0.3)
  (flymake-start-on-save-buffer t)
  (flymake-show-diagnostics-at-end-of-line 'short))

(use-package eldoc
  :custom
  (eldoc-idle-delay 0.2)
  (eldoc-echo-area-use-multiline-p t))

(use-package lsp-mode
  :init
  (setopt lsp-keymap-prefix "C-c l")
  (setopt lsp-enable-on-type-formatting nil)
  :commands (lsp lsp-deferred)
  :custom
  (lsp-diagnostics-provider :flymake)
  (lsp-keep-workspace-alive nil)
  (lsp-log-io nil)
  (lsp-enable-xref t)
  (lsp-idle-delay 0.5)
  (lsp-enable-symbol-highlighting t)
  (lsp-enable-links t)
  (lsp-headerline-breadcrumb-enable t)
  (lsp-tailwindcss-add-on-mode t)
  (lsp-tailwindcss-skip-config-check t)
  (lsp-enable-suggest-server-download nil)
  (lsp-clients-typescript-max-ts-server-memory (* 2 1024))
  :config
  (advice-add 'lsp-tailwindcss--server-path :override
    (lambda ()
      (or (executable-find "tailwindcss-language-server")
        (lsp-tailwindcss--server-path))))
  :hook
  ((lsp-mode . lsp-enable-which-key-integration)
    (lsp-completion-mode .
      (lambda ()
        (setq-local completion-category-defaults
          (assoc-delete-all 'lsp-capf completion-category-defaults))))
    (lsp-headerline-breadcrumb-mode .
      (lambda ()
        (if lsp-headerline-breadcrumb-mode
          (add-hook 'consult-after-jump-hook #'lsp-headerline-check-breadcrumb nil t)
          (remove-hook 'consult-after-jump-hook #'lsp-headerline-check-breadcrumb t))))))

(use-package lsp-ui
  :after lsp-mode
  :commands lsp-ui-mode
  :custom
  (lsp-ui-doc-enable t)
  (lsp-ui-doc-show-with-cursor nil)
  (lsp-ui-doc-show-with-mouse nil)
  (lsp-ui-sideline-show-hover nil)
  (lsp-ui-sideline-update-mode 'line)
  (lsp-ui-sideline-show-diagnostics nil)
  (lsp-ui-sideline-show-code-actions nil))

(use-package lsp-dart
  :after lsp-mode
  :hook (dart-mode . my/lsp-dart)
  :config
  (defun my/lsp-dart ()
    (when-let* ((root (getenv "FLUTTER_SDK")))
      (setq-local lsp-dart-flutter-sdk-dir (directory-file-name (expand-file-name root))
        lsp-dart-sdk-dir (expand-file-name "bin/cache/dart-sdk" root)))
    (lsp-deferred))
  :custom
  (lsp-dart-main-code-lens t)
  (lsp-dart-test-code-lens t)
  (lsp-dart-closing-labels t)
  (lsp-dart-flutter-widget-guides nil)
  (lsp-dart-dap-flutter-hot-reload-on-save t))

(use-package dap-mode)

(provide 'config/lsp)
