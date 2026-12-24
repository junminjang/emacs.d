;;; my-browser.el --- Web browsing with WebKit -*- lexical-binding: t -*-

(require 'seq)

(defun my/browse--url (input)
  "Turn INPUT into a URL, or a web search if it does not look like one."
  (cond ((string-match-p "\\`[a-z]+://" input) input)
        ((string-match-p "\\`localhost\\([:/]\\|\\'\\)" input)
         (concat "http://" input))
        ((string-match-p "\\`[^ ]+\\.[^ ]+\\'" input) (concat "https://" input))
        (t (concat "https://www.google.com/search?q=" (url-hexify-string input)))))

(defun my/browse (input &optional new-tab)
  "Open INPUT, a URL or search terms, in WebKit; with prefix, in a NEW-TAB."
  (interactive "sURL or search: \nP")
  ;; WebKit reuses its session without showing it
  (when-let* (((not new-tab))
              (buffer (seq-find (lambda (b)
                                  (with-current-buffer b
                                    (derived-mode-p 'xwidget-webkit-mode)))
                                (buffer-list))))
    (pop-to-buffer-same-window buffer))
  (xwidget-webkit-browse-url (my/browse--url input) new-tab))

(defun my/browse-new-tab (input)
  "Open INPUT, a URL or search terms, in a new WebKit tab."
  (interactive "sNew tab, URL or search: ")
  (my/browse input t))

(defun my/browse--tab-name (buffer &optional _buffers)
  "Return the page title of BUFFER, or its URL while loading."
  (let* ((xwidget (with-current-buffer buffer (xwidget-at (point-min))))
         (title (and xwidget (xwidget-webkit-title xwidget)))
         (name (cond ((null xwidget) (buffer-name buffer))
                     ((string-empty-p (or title ""))
                      (or (xwidget-webkit-uri xwidget) ""))
                     (t title))))
    (format " %s " (truncate-string-to-width name 24 nil nil t))))

(defun my/browse-tabs-setup ()
  "Show WebKit buffers as tabs."
  ;; no prompt when closing a tab
  (when-let* ((xwidget (xwidget-at (point-min))))
    (set-xwidget-query-on-exit-flag xwidget nil))
  (setq-local tab-line-tabs-function #'tab-line-tabs-mode-buffers
              tab-line-tab-name-function #'my/browse--tab-name
              tab-line-new-button-show nil)
  (tab-line-mode 1))

(setq xwidget-webkit-buffer-name-format "web: %T")
(add-hook 'xwidget-webkit-mode-hook #'my/browse-tabs-setup)

(global-set-key (kbd "C-c b") #'my/browse)
(with-eval-after-load 'xwidget
  (define-key xwidget-webkit-mode-map "g" #'my/browse)
  (define-key xwidget-webkit-mode-map "t" #'my/browse-new-tab)
  (define-key xwidget-webkit-mode-map "k" #'kill-current-buffer)
  (define-key xwidget-webkit-mode-map "[" #'tab-line-switch-to-prev-tab)
  (define-key xwidget-webkit-mode-map "]" #'tab-line-switch-to-next-tab))

(provide 'my-browser)
;;; my-browser.el ends here
