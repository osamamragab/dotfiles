;;; -*- lexical-binding: t; -*-

(defun my/vterm-project-buffers ()
  "Return the vterm buffers belonging to the current project."
  (when-let* ((proj (project-current)))
    (seq-filter (lambda (b) (eq (buffer-local-value 'major-mode b) 'vterm-mode))
      (project-buffers proj))))

(defun my/vterm-project (&optional new)
  "Switch to a vterm in the current project, or create one.
With prefix argument NEW, always create a new one."
  (interactive "P")
  (let* ((proj (project-current t))
          (default-directory (project-root proj))
          (bufs (my/vterm-project-buffers)))
    (if (and bufs (not new))
      (pop-to-buffer-same-window (car bufs))
      (vterm (generate-new-buffer-name (format "vterm %s" (project-name proj)))))))

(defun my/vterm-project-list-buffers ()
  "Pick one of the current project's vterm buffers."
  (interactive)
  (if-let* ((bufs (my/vterm-project-buffers)))
    (pop-to-buffer-same-window
      (get-buffer (completing-read "Vterm buffer: " (mapcar #'buffer-name bufs) nil t)))
    (user-error "No vterm buffers in this project")))

(use-package vterm
  :bind (("C-x m" . vterm)
          :map vterm-mode-map
          ("C-s" . consult-line)
          ("M-p" . (lambda () (interactive) (vterm-send-key "p" nil nil t)))
          ("M-n" . (lambda () (interactive) (vterm-send-key "n" nil nil t)))
          :map project-prefix-map
          ("m" . my/vterm-project)
          ("M" . my/vterm-project-list-buffers))
  :hook
  ((vterm-mode . (lambda ()
                   (setq-local confirm-kill-processes nil
                     mode-line-format nil))))
  :init
  (setopt vterm-timer-delay 0.05
    vterm-max-scrollback 5000)
  :config
  (setopt vterm-buffer-name-string "vterm %s")
  (add-to-list 'project-switch-commands '(my/vterm-project "Vterm") t)
  (add-to-list 'project-switch-commands '(my/vterm-project-list-buffers "Vterm buffers") t)
  (add-to-list 'vterm-eval-cmds '("magit-status-setup-buffer" magit-status-setup-buffer)))

;; (with-eval-after-load 'evil
;;   (evil-set-initial-state 'vterm-mode 'emacs))

(dolist (hook '(vterm-mode-hook term-mode-hook eshell-mode-hook))
  (add-hook hook (lambda () (setq-local show-trailing-whitespace nil))))

(defvar-local my/term-scratch-key nil
  "Identity of the project or directory this terminal belongs to.")

(defun my/term-scratch--buffer (key)
  "Return the scratch terminal buffer belonging to KEY, or nil.
A terminal whose shell has exited is killed rather than returned."
  (when-let* ((buf (seq-find (lambda (b)
                               (and (eq (buffer-local-value 'major-mode b) 'vterm-mode)
                                 (equal (buffer-local-value 'my/term-scratch-key b) key)))
                     (buffer-list))))
    (if (when-let* ((proc (get-buffer-process buf)))
          (process-live-p proc))
      buf
      (kill-buffer buf)
      nil)))

(defun term-scratch ()
  "Toggle a dedicated vterm for this project in a bottom side window.
Outside a project, one terminal per `default-directory'."
  (interactive)
  (require 'vterm)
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
                 (let ((default-directory (if (file-remote-p root)
                                            (expand-file-name "~")
                                            root)))
                   (vterm name))
                 ;; Keep title updates from renaming this buffer, otherwise the
                 ;; toggle cannot find it again.
                 (setq-local vterm-buffer-name-string nil)
                 (setq-local my/term-scratch-key key)
                 (current-buffer)))
             action))))))

(provide 'config/term)
