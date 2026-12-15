;;; feed.el --- RSS feed configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Elfeed and feed protocol configuration.

;;; Code:

(use-package elfeed
  :ensure t
  :custom
  (elfeed-use-curl t)
  (elfeed-curl-timeout 36000))

(use-package elfeed-protocol
  :ensure t
  :demand t
  :after elfeed
  :custom
  (elfeed-protocol-enabled-protocols '(fever))
  (elfeed-protocol-fever-update-unread-only nil)
  (elfeed-protocol-fever-fetch-category-as-tag t)
  (elfeed-feeds
    (when-let* ((entry (car (auth-source-search :host "miniflux-fever" :max 1)))
                 (api-url (plist-get entry :server))
                 (user (plist-get entry :user))
                 (secret (plist-get entry :secret))
                 (pass (if (functionp secret) (funcall secret) secret))
                 (host (url-host (url-generic-parse-url api-url))))
      `((,(format "fever+https://%s@%s" user host)
          :api-url ,api-url
          :password ,pass))))
  :config
  (elfeed-protocol-enable))

(provide 'config/feed)
;;; feed.el ends here
