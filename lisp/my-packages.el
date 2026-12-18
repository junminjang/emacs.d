;;; my-packages.el --- Package bootstrap -*- lexical-binding: t -*-

(require 'package)
(setq package-user-dir (expand-file-name "elpa" user-emacs-directory)
      package-install-upgrade-built-in t)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

(package-initialize)

(unless package-archive-contents
  (package-read-all-archive-contents))

;; a stale archive list makes installs fail
(defvar my/package-refreshed nil)
(defun my/package-install-quietly (install &rest args)
  "Refresh archives once per session; drop compile warnings raised during init."
  (unless my/package-refreshed
    (setq my/package-refreshed t)
    (package-refresh-contents))
  (let ((delayed-warnings-list delayed-warnings-list))
    (apply install args)))
(advice-add 'package-install :around #'my/package-install-quietly)
(advice-add 'package-vc-install :around #'my/package-install-quietly)

(require 'use-package)
(setq use-package-always-ensure t)

;; Magit needs a newer transient
(unless (package-installed-p 'transient '(0 13))
  (package-install 'transient))

(provide 'my-packages)
;;; my-packages.el ends here
