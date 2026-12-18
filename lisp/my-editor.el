;;; my-editor.el --- Editing defaults and host environment -*- lexical-binding: t -*-

(require 'use-package)

(require 'nano-defaults)
(require 'nano-session)
(require 'nano-bindings)

;; Nano's version counts Corfu's hidden frame
(defun my/delete-frame-or-kill-emacs ()
  "Delete this frame if another one is showing, otherwise quit Emacs."
  (interactive)
  (if (cdr (filtered-frame-list
            (lambda (frame)
              (and (frame-visible-p frame) (not (frame-parent frame))))))
      (delete-frame)
    (save-buffers-kill-terminal)))
(global-set-key (kbd "C-x C-c") #'my/delete-frame-or-kill-emacs)

;; undo Nano's M-RET override in Org
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "<M-return>") #'org-meta-return))

(global-auto-revert-mode 1)

(delete-selection-mode 1)

;; lock files break file watchers
(setq create-lockfiles nil)

;; Option=Meta, Cmd=Super, right Option=input
(when (eq system-type 'darwin)
  (setq mac-option-modifier       'meta
        mac-command-modifier      'super
        mac-right-option-modifier 'none
        mac-pass-command-to-system t))

;; Dock-launched Emacs lacks the shell PATH
(dolist (dir (append '("~/.local/bin" "~/.cargo/bin" "~/.elan/bin")
                    (when (eq system-type 'darwin)
                      (list "/Library/TeX/texbin" "/opt/homebrew/bin"
                            ;; Nix; later entries take priority
                            "/run/current-system/sw/bin"
                            (concat "/etc/profiles/per-user/" user-login-name "/bin")))))
  (let ((dir (expand-file-name dir)))
    (when (file-directory-p dir)
      (add-to-list 'exec-path dir)
      (setenv "PATH" (concat dir path-separator (getenv "PATH"))))))

(electric-pair-mode 1)

;; undo Nano's minimal highlighting
(setq font-lock-maximum-decoration t)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)

(use-package which-key
  :ensure nil
  :demand t
  :custom
  (which-key-idle-delay 0.5)
  :config
  (which-key-mode 1))

(use-package saveplace
  :ensure nil
  :demand t
  :custom
  (save-place-file (expand-file-name ".cache/places" user-emacs-directory))
  :config
  (make-directory (file-name-directory save-place-file) t)
  (save-place-mode 1))

(provide 'my-editor)
;;; my-editor.el ends here
