;;; my-lsp.el --- Eglot integration -*- lexical-binding: t -*-

(require 'use-package)

;; other languages hook in from their own files
(use-package eglot
  :ensure nil
  :hook ((python-mode python-ts-mode rust-mode rust-ts-mode) . eglot-ensure)
  :bind (:map eglot-mode-map
              ("C-c l r" . eglot-rename)
              ("C-c l a" . eglot-code-actions)
              ("C-c l f" . eglot-format-buffer)
              ("C-c l h" . eldoc-doc-buffer)
              ("C-c l i" . eglot-inlay-hints-mode))
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)
  (eglot-extend-to-xref t)
  (eglot-events-buffer-config '(:size 0 :format full))
  :config
  ;; ty + ruff via rassumfrassum
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("rass" "python")))
  (add-to-list 'eglot-server-programs
               '((rust-mode rust-ts-mode)
                 . ("rust-analyzer"
                    :initializationOptions (:check (:command "clippy"))))))

(use-package flymake
  :ensure nil
  :bind (:map flymake-mode-map
              ("C-c l n" . flymake-goto-next-error)
              ("C-c l p" . flymake-goto-prev-error)
              ("C-c l d" . consult-flymake)))

;; no-op without a server
(defun my/eglot-format-on-save ()
  (when (eglot-managed-p)
    (eglot-format-buffer)))
(dolist (hook '(python-mode-hook python-ts-mode-hook rust-mode-hook rust-ts-mode-hook
                elm-mode-hook))
  (add-hook hook (lambda ()
                   (add-hook 'before-save-hook #'my/eglot-format-on-save nil t))))

;; C-M-. project symbols; C-u for all
(use-package consult-eglot
  :after eglot
  :bind (:map eglot-mode-map
              ([remap xref-find-apropos] . consult-eglot-symbols))
  :config
  (advice-add 'consult-eglot-symbols :around #'my/consult-eglot-setup)
  (advice-add 'consult-eglot--make-async-source :around
              #'my/consult-eglot-project-only)
  (advice-add 'consult-eglot--transformer :around
              #'my/consult-eglot-fast-transformer))

;; string ops only: TRAMP path calls are slow
(defvar my/consult-eglot--context nil
  "During a search: (ROOT HOME ALL).")

(defun my/consult-eglot-setup (search)
  "Run SEARCH with project paths resolved once, and remote preview on M-.."
  (let* ((remote (file-remote-p default-directory))
         (home (file-name-as-directory
                (if remote
                    (tramp-get-home-directory
                     (tramp-dissect-file-name default-directory))
                  (expand-file-name "~"))))
         (root (file-name-as-directory
                (file-local-name
                 (expand-file-name
                  (if-let* ((project (project-current)))
                      (project-root project)
                    default-directory)))))
         ;; tramp-rpc may keep a literal ~
         (root (cond ((string-prefix-p "~/" root)
                      (concat home (substring root 2)))
                     ;; local servers report true paths
                     ((not remote) (file-truename root))
                     (t root)))
         (my/consult-eglot--context (list root home current-prefix-arg))
         (consult-preview-key (if remote "M-." consult-preview-key)))
    (funcall search)))

(defun my/consult-eglot--path (uri)
  "Server-side file path of URI."
  (url-unhex-string (string-remove-prefix "file://" uri)))

(defun my/consult-eglot--in-project-p (symbol-info)
  "Non-nil if SYMBOL-INFO is defined in the project, outside .lake/."
  (let ((root (car my/consult-eglot--context))
        (path (my/consult-eglot--path
               (plist-get (plist-get symbol-info :location) :uri))))
    (and (string-prefix-p root path)
         (not (string-prefix-p ".lake/" (substring path (length root)))))))

(defun my/consult-eglot-project-only (make servers)
  "Wrap the async source MAKE builds for SERVERS to keep project symbols."
  (let ((source (funcall make servers)))
    (if (or (null my/consult-eglot--context)
            (nth 2 my/consult-eglot--context))
        source
      (lambda (async)
        (funcall source
                 (lambda (action)
                   (funcall async
                            (if (consp action)
                                (seq-filter #'my/consult-eglot--in-project-p
                                            action)
                              action))))))))

(defun my/consult-eglot-fast-transformer (transform symbol-info)
  "Build TRANSFORM's candidate for SYMBOL-INFO without file-name handlers."
  (pcase-let ((`(,root ,home) my/consult-eglot--context))
    (if (not root)
        (funcall transform symbol-info)
      (eglot--dbind ((SymbolInformation) name kind location) symbol-info
        (eglot--dbind ((Location) uri range) location
          (let* ((path (my/consult-eglot--path uri))
                 (shown (cond ((string-prefix-p root path)
                               (substring path (length root)))
                              ((string-prefix-p home path)
                               (concat "~/" (substring path (length home))))
                              (t path)))
                 (kind-name (alist-get kind eglot--symbol-kind-names)))
            (propertize
             (concat name " "
                     (consult-eglot--format-file-line-match
                      shown (1+ (plist-get (plist-get range :start) :line))))
             'consult--type (or (car (rassoc kind-name consult-eglot-narrow))
                                (car (rassoc "Other" consult-eglot-narrow)))
             'consult--candidate symbol-info)))))))

(use-package eglot-booster
  :vc (:url "https://github.com/jdtsmith/eglot-booster" :rev :newest)
  :after eglot
  :custom (eglot-booster-io-only t)  ; Emacs 30 parses JSON natively
  (eglot-booster-no-remote-boost t)
  :config
  (when (executable-find "emacs-lsp-booster")
    (eglot-booster-mode 1)))

(provide 'my-lsp)
;;; my-lsp.el ends here
