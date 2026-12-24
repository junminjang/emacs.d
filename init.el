;;; init.el --- Modular Emacs configuration -*- lexical-binding: t -*-

;; works with: emacs -q -l init.el
(setq user-emacs-directory
      (file-name-as-directory
       (file-name-directory (or load-file-name buffer-file-name))))
(when (version< emacs-version "30.1")
  (error "This configuration requires Emacs 30.1+; this Emacs is %s" emacs-version))

(dolist (file '("nano-emacs/nano-layout.el" "lisp/nano-tools/nano-popup.el"))
  (unless (file-readable-p (expand-file-name file user-emacs-directory))
    (error "Missing %s; run: git -C %s submodule update --init --recursive"
           file (shell-quote-argument user-emacs-directory))))
(dolist (directory '("nano-emacs" "lisp/nano-tools" "lisp"))
  (add-to-list 'load-path (expand-file-name directory user-emacs-directory)))

;; Nano files lack the cookie
(setq warning-inhibit-types '((files missing-lexbind-cookie)))

;; load order matters
(require 'my-packages)
(require 'my-remote)
(require 'my-ui)
(require 'my-editor)
(require 'my-terminal)
(require 'my-completion)
(require 'my-lsp)
(require 'my-languages)
(require 'my-latex)
(require 'my-git)
(require 'my-windows)
(require 'my-org)
(require 'my-browser)

;;; init.el ends here
