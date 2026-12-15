;;; early-init.el --- Early Emacs initialization -*- lexical-binding: t; -*-

;;; Commentary:
;; Early startup settings applied before package initialization.

;;; Code:

(setopt package-enable-at-startup nil
  inhibit-startup-screen t
  inhibit-startup-message t
  initial-scratch-message nil
  initial-buffer-choice t
  native-comp-async-report-warnings-errors 'silent
  line-spacing 0.12
  menu-bar-mode nil
  tool-bar-mode nil
  scroll-bar-mode nil
  use-dialog-box nil
  focus-follows-mouse nil
  cursor-type 'box
  tab-bar-show nil
  tab-bar-close-button-show nil
  use-short-answers t
  visible-bell nil
  ring-bell-function 'ignore
  indicate-empty-lines t
  show-trailing-whitespace t
  indent-line-function 'insert-tab
  cursor-in-non-selected-windows nil
  highlight-nonselected-windows nil
  kill-do-not-save-duplicates t
  save-interprogram-paste-before-kill t
  reb-re-syntax 'string
  ffap-machine-p-known 'reject
  window-combination-resize t
  set-mark-command-repeat-pop t
  help-window-select t)

(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))
(menu-bar-mode -1)

(set-language-environment "UTF-8")
(set-charset-priority 'unicode)
(setopt locale-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)
; (set-default-toplevel-value 'lexical-binding t)

(set-face-attribute 'default nil :family "monospace" :height 130)
(set-face-attribute 'fixed-pitch nil :family "monospace")
(set-face-attribute 'variable-pitch nil :family "sans-serif")
(set-face-attribute 'font-lock-comment-face nil :slant 'italic)
(set-face-attribute 'font-lock-keyword-face nil :slant 'italic)
(set-face-attribute 'mouse nil :background "#ffffcc" :inherit 'highlight)
(set-fontset-font t 'emoji (font-spec :family "emoji") nil 'prepend)

(setenv "LSP_USE_PLISTS" "true")
;;; early-init.el ends here
