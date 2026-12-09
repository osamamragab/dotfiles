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

(with-eval-after-load 'evil
  (evil-set-initial-state 'vterm-mode 'emacs))

(dolist (hook '(vterm-mode-hook term-mode-hook eshell-mode-hook))
  (add-hook hook (lambda () (setq-local show-trailing-whitespace nil))))

(defun term-scratch ()
  "Toggle a dedicated vterm terminal in a bottom side window."
  (interactive)
  (require 'vterm)
  (require 'project)
  (let* ((name    "*scratch-terminal*")
          (action '((display-buffer-reuse-window display-buffer-in-side-window)
                     (side . bottom)
                     (slot . 0)
                     (window-height . 0.3)
                     (window-parameters . ((no-delete-other-windows . t)))))
          (buf    (get-buffer name))
          (win    (and buf (get-buffer-window buf))))
    (cond
      ((eq win (selected-window)) (delete-window win))
      (win (select-window win))
      (t (select-window
           (display-buffer
             (or buf
               (save-window-excursion
                 (let* ((root (when-let* ((proj (project-current)))
                                (project-root proj)))
                         (default-directory (or root default-directory)))
                   (vterm name))
                 ;; Stop terminal title updates from renaming this buffer,
                 ;; otherwise the toggle can't find it again.
                 (setq-local vterm-buffer-name-string nil)
                 (current-buffer)))
             action))))))

(provide 'config/term)
