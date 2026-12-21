;;; modes.el --- Major mode configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Language and filetype major mode setup.

;;; Code:

(use-package paren
  :ensure nil
  :init
  (setopt show-paren-delay 0
    show-paren-when-point-inside-paren t
    show-paren-when-point-in-periphery t))

(use-package python
  :ensure nil
  :custom
  (python-indent-guess-indent-offset nil)
  (python-indent-offset 4))

(use-package dart-mode
  :mode "\\.dart\\'")

(provide 'config/modes)
;;; modes.el ends here
