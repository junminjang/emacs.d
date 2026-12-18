;;; my-completion.el --- Search and navigation -*- lexical-binding: t -*-

(require 'use-package)

(use-package dired
  :ensure nil
  :bind ("C-c d" . dired-jump)
  :hook (dired-mode . dired-hide-details-mode)
  :custom
  ;; default target: the other pane
  (dired-dwim-target t))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :init
  (global-corfu-mode))

(use-package vertico
  :demand t
  :custom
  (vertico-count 10)
  (vertico-resize t)
  (vertico-cycle t)
  :config
  (vertico-mode 1))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides
   '((file (styles partial-completion orderless)))))

(use-package marginalia
  :demand t
  :config
  (marginalia-mode 1))

(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("C-c r" . consult-recent-file)
         ("C-c s" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("C-c i" . consult-imenu)
         ("M-y" . consult-yank-pop))
  :custom
  (consult-preview-key '(:debounce 0.15 any)))

(use-package embark
  :bind (("C-." . embark-act)
         ("C-h B" . embark-bindings)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(defun my/find-file-home ()
  "Find a file by name under the current host's home, outside projects."
  (interactive)
  (require 'consult)
  (let* ((remote (file-remote-p default-directory))
         (directory (if remote (concat remote "~/") (expand-file-name "~/")))
         (consult-fd-args
          (list (cond ((executable-find "fd" remote) "fd")
                      ((executable-find "fdfind" remote) "fdfind")
                      (t (user-error "Install fd on the current host")))
                "--color=never" "--type" "f" "--type" "l"
                "--hidden" "--no-ignore" "--fixed-strings" "--ignore-case"
                "--exclude" ".git" "--exclude" "node_modules"
                "--exclude" ".venv" "--exclude" "__pycache__"
                "--exclude" ".rustup" "--exclude" ".elan"
                "--exclude" ".cargo/registry" "--exclude" ".cargo/git"
                "--exclude" "target" "--exclude" ".lake"
                "--exclude" ".cache" "--exclude" "Library/Caches")))
    ;; explicit dir, else Consult uses the project
    (consult-fd directory)))

(global-set-key (kbd "C-c f") #'my/find-file-home)
(global-set-key (kbd "C-c p") #'project-find-file)

(provide 'my-completion)
;;; my-completion.el ends here
