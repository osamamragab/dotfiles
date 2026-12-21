;;; llms.el --- LLM integration configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Configuration for GPTel and ECA LLM integrations.

;;; Code:

(use-package gptel
  :config
  (defvar my/--openrouter-key nil
    "Cached OpenRouter API key.")
  (defun my/openrouter-api-key ()
    "Read the OpenRouter API key from pass."
    (or (bound-and-true-p my/--openrouter-key)
      (setopt my/--openrouter-key
        (string-trim
          (shell-command-to-string "pass acc/openrouter.ai | sed -n 's/api_key:\s\+\?\(.*\)/\1/p'")))))
  (setopt gptel-default-mode 'org-mode)
  (setopt gptel-backend
    (gptel-make-openai "OpenRouter"
      :host "openrouter.ai"
      :endpoint "/api/v1/chat/completions"
      :stream t
      :key #'my/openrouter-api-key
      :models '(qwen/qwen3.8-27b:free
                 meta-llama/llama-3.3-70b-instruct:free
                 mistralai/mistral-small-3.1-24b-instruct:free
                 google/gemma-3-27b-it:free))))

(use-package eca
  :hook (prog-mode . eca-completion-mode)
  :bind (("M-\\" . eca-complete)
         :map eca-completion-map
         ("C-\\" . eca-completion-accept)))

(provide 'config/llms)
;;; llms.el ends here
