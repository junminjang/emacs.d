;;; my-remote.el --- PSL remote development -*- lexical-binding: t -*-

(require 'use-package)

;; pinned: must match the deployed server
(use-package tramp-rpc
  :after tramp
  :vc (:url "https://github.com/ArthurHeymans/emacs-tramp-rpc"
            :rev "v0.16.0" :lisp-dir "lisp")
  :custom
  (tramp-rpc-deploy-local-cache-directory
   (expand-file-name ".cache/tramp-rpc" user-emacs-directory))
  (tramp-rpc-deploy-git-build-policy 'release))

(defcustom my/remote-hosts '("psl3.hanyang.ac.kr" "psl2.hanyang.ac.kr")
  "Lab servers offered by `my/remote-connect'."
  :type '(repeat string)
  :group 'tramp)

(defcustom my/remote-user nil
  "Account name on the lab servers; nil asks once and saves it in custom.el."
  :type '(choice (const nil) string)
  :group 'tramp)

(with-eval-after-load 'tramp
  (setq tramp-verbose 0)
  (connection-local-set-profile-variables
   'my/psl-environment
   '((tramp-remote-path . ("~/.local/bin" "~/.cargo/bin" "~/.elan/bin"
                           "~/local/bin" tramp-default-remote-path))))
  (dolist (host my/remote-hosts)
    (connection-local-set-profiles
     `(:application tramp :machine ,host)
     'my/psl-environment)))

(defun my/remote-user ()
  "Return the lab account name, asking and saving it the first time."
  (or my/remote-user
      (let ((user (read-string "Lab server account: " user-login-name)))
        (customize-save-variable 'my/remote-user user)
        user)))

(defun my/remote-connect (host &optional plain-ssh)
  "Browse HOST via RPC.  With a prefix argument, use standard TRAMP SSH."
  (interactive
   (list (completing-read "Server: " my/remote-hosts nil t)
         current-prefix-arg))
  (dired (format "/%s:%s@%s:~/" (if plain-ssh "ssh" "rpc") (my/remote-user) host)))

(global-set-key (kbd "C-c e") #'my/remote-connect)

(defun my/remote-shell-setup ()
  "Use a shell available on PSL, before language mode hooks start processes."
  (when (file-remote-p default-directory)
    (setq-local shell-file-name "/bin/bash"
                explicit-shell-file-name "/bin/bash")))

(add-hook 'prog-mode-hook #'my/remote-shell-setup)
(add-hook 'text-mode-hook #'my/remote-shell-setup)
(add-hook 'dired-mode-hook #'my/remote-shell-setup)
(add-hook 'magit-mode-hook #'my/remote-shell-setup)

(provide 'my-remote)
;;; my-remote.el ends here
