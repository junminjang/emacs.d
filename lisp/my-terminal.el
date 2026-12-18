;;; my-terminal.el --- F12 bottom terminal -*- lexical-binding: t -*-

(require 'use-package)

(require 'nano-popup)

(use-package eat
  :custom
  (eat-kill-buffer-on-exit t)
  :config
  ;; macOS tic can't read eat's bundled terminfo
  (when (eq system-type 'darwin)
    (let ((dir (expand-file-name "eat-terminfo" user-emacs-directory))
          (src (expand-file-name "eat.ti" eat--install-path)))
      (when (file-newer-than-file-p src (expand-file-name "65/eat-truecolor" dir))
        (make-directory dir t)
        (call-process "/usr/bin/tic" nil nil nil "-x" "-o" dir src))
      (setq eat-term-terminfo-directory dir)))
  ;; let F12 through to Emacs
  (add-to-list 'eat-semi-char-non-bound-keys [f12])
  (eat-update-semi-char-mode-map))

(defun my/eat-track-remote-directory (original terminal host directory)
  "Keep remote Eat directory reports on their existing TRAMP connection."
  (if-let* ((remote (file-remote-p default-directory)))
      (when eat-enable-directory-tracking
        (setq default-directory
              (concat remote (file-name-as-directory (file-local-name directory)))))
    (funcall original terminal host directory)))

(with-eval-after-load 'eat
  (advice-add 'eat--set-cwd :around #'my/eat-track-remote-directory))

(defun my/term ()
  "Toggle a bottom terminal for the current host, keeping hosts separate."
  (interactive)
  (require 'eat)
  (let* ((remote (file-remote-p default-directory))
         (eat-buffer-name (if remote (format "*eat:%s*" remote) eat-buffer-name))
         ;; remote hosts keep their own terminfo
         (eat-term-terminfo-directory
          (if remote (file-local-name (expand-file-name (concat remote "~/.terminfo")))
            eat-term-terminfo-directory))
         (eat-term-shell-integration-directory
          (if remote (file-local-name
                      (expand-file-name (concat remote "~/.cache/emacs/eat/integration")))
            eat-term-shell-integration-directory)))
    (if (get-buffer eat-buffer-name)
        (nano-popup eat-buffer-name)
      (let ((display-buffer-alist `((,(regexp-quote eat-buffer-name)
                                     (display-buffer-at-bottom)
                                     (window-height . 12)
                                     (dedicated . t)))))
        (eat-other-window (when remote "/bin/bash"))))))

(global-set-key (kbd "<f12>") #'my/term)

(provide 'my-terminal)
;;; my-terminal.el ends here
