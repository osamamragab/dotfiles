;;; term.el --- Terminal configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Ghostel terminal integration and scratch terminal helpers.

;;; Code:

(use-package ghostel
  :bind (:map ghostel-semi-char-mode-map
          ("C-s" . consult-line)
          ("M-p" . (lambda () (interactive) (ghostel-send-key "p" "ctrl")))
          ("M-n" . (lambda () (interactive) (ghostel-send-key "n" "ctrl"))))
  :hook
  ((ghostel-mode . (lambda ()
                     (setq-local ghostel-query-before-killing nil
                       confirm-kill-processes nil
                       mode-line-format nil))))
  :init
  (setopt ghostel-timer-delay 0.05)
  :config
  (add-to-list 'ghostel-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

(use-package ghostel-project
  :ensure nil
  :bind (:map project-prefix-map
          ("m" . ghostel-project)
          ("M" . ghostel-project-list-buffers))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t)
  (add-to-list 'project-switch-commands '(ghostel-project-list-buffers "Ghostel buffers") t)
  ;; Let `project-kill-buffers' (C-x p k) kill the project's terminals too.
  (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))

(use-package ghostel-compile
  :ensure nil
  :hook (after-init . ghostel-compile-global-mode))

(use-package ghostel-org
  :ensure nil
  :after org
  :demand t)

(use-package consult-ghostel
  :if (locate-library "consult-ghostel")
  :hook (after-init . consult-ghostel-mode)
  :bind (("C-x m" . consult-ghostel)
          :map project-prefix-map
          ("m" . consult-ghostel-project)
          :map ghostel-semi-char-mode-map
          ("C-c h" . consult-ghostel-history)))

(use-package evil-ghostel
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode))

(dolist (hook '(ghostel-mode-hook term-mode-hook eshell-mode-hook))
  (add-hook hook (lambda () (setq-local show-trailing-whitespace nil))))

(defvar-local my/term-scratch-key nil
  "Identity of the project or directory this terminal belongs to.")

(defun my/term-scratch--buffer (key)
  "Return the scratch terminal buffer belonging to KEY, or nil.
A terminal whose process has exited is killed rather than returned."
  (when-let* ((buf (seq-find (lambda (b)
                               (and (eq (buffer-local-value 'major-mode b) 'ghostel-mode)
                                 (equal (buffer-local-value 'my/term-scratch-key b) key)))
                     (buffer-list))))
    ;; Local ghostel buffers use a native PTY and may have no Emacs process,
    ;; so only treat a buffer as dead when it has a process that is not live.
    (let ((proc (get-buffer-process buf)))
      (if (or (null proc) (process-live-p proc))
        buf
        (kill-buffer buf)
        nil))))

(defun term-scratch ()
  "Toggle a dedicated ghostel terminal for this project in a bottom side window.
Outside a project, one terminal per `default-directory'."
  (interactive)
  (require 'ghostel)
  (require 'project)
  (let* ((proj  (project-current))
          (root  (if proj (project-root proj) default-directory))
          (key   (abbreviate-file-name (directory-file-name root)))
          (label (if proj (project-name proj) key))
          (name  (format "*scratch-terminal: %s*" label))
          (action '((display-buffer-reuse-window display-buffer-in-side-window)
                     (side . bottom)
                     (slot . 0)
                     (window-height . 0.3)
                     (window-parameters . ((no-delete-other-windows . t)))))
          (buf (my/term-scratch--buffer key))
          (win (and buf (get-buffer-window buf))))
    (cond
      ((eq win (selected-window)) (delete-window win))
      (win (select-window win))
      (t (select-window
           (display-buffer
             (or buf
               (save-window-excursion
                 ;; `ghostel' names the new buffer from `ghostel-buffer-name'.
                 (let ((default-directory root)
                        (ghostel-buffer-name name))
                   (ghostel))
                 (setq-local my/term-scratch-key key)
                 (current-buffer)))
             action))))))

(provide 'config/term)
;;; term.el ends here
