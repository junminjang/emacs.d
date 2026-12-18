;;; my-latex.el --- LaTeX editing with AUCTeX and Texlab -*- lexical-binding: t -*-

(require 'eglot)
(require 'server)

(use-package latex
  :ensure auctex
  :defer t
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-PDF-mode t)
  (TeX-command-default "LaTeXMk")
  (TeX-source-correlate-mode t)
  (TeX-source-correlate-method 'synctex)
  (TeX-source-correlate-start-server t)
  (TeX-view-program-selection '((output-pdf "Skim")))
  (TeX-view-program-list
   '(("Skim" "/Applications/Skim.app/Contents/SharedSupport/displayline -r -g %n %o %b")))
  :hook ((LaTeX-mode . my/latex-setup)
         (LaTeX-mode . LaTeX-math-mode)
         (LaTeX-mode . turn-on-reftex)
         (LaTeX-mode . visual-line-mode))
  :bind (:map LaTeX-mode-map
              ("C-c C-a" . my/latex-build)
              ("C-c v" . my/latex-forward-search)))

(add-to-list 'eglot-server-programs
             '((LaTeX-mode latex-mode tex-mode bibtex-mode) . ("texlab")))

;; override per project in .dir-locals.el
(setq-default
 eglot-workspace-configuration
 (plist-put
  (default-value 'eglot-workspace-configuration) :texlab
  '(:build (:executable "latexmk"
            :args ["-pdf" "-interaction=nonstopmode" "-file-line-error"
                   "-synctex=1" "%f"]
            :onSave t :forwardSearchAfter :json-false)
    :forwardSearch
    (:executable "/Applications/Skim.app/Contents/SharedSupport/displayline"
     :args ["-r" "-g" "%l" "%p" "%f"])
    :chktex (:onOpenAndSave t :onEdit :json-false)
    :diagnosticsDelay 500)))

(defun my/latex-forward-search ()
  "Show the PDF at point, keeping keyboard focus in Emacs."
  (interactive)
  (unless (eglot-managed-p) (user-error "Texlab is still connecting"))
  (jsonrpc-async-request
   (eglot-current-server) :textDocument/forwardSearch
   (eglot--TextDocumentPositionParams)
   :success-fn (lambda (result)
                 (unless (eq (plist-get result :status) 0)
                   (message "PDF sync failed; build first with C-c C-a")))))

(defun my/latex-build ()
  "Build with Texlab; a modified buffer is saved first."
  (interactive)
  (unless (eglot-managed-p) (user-error "Texlab is still connecting"))
  (if (buffer-modified-p)
      (save-buffer)
    (jsonrpc-async-request
     (eglot-current-server) :textDocument/build
     (list :textDocument (eglot--TextDocumentIdentifier))
     :timeout 300
     :success-fn (lambda (result)
                   (unless (eq (plist-get result :status) 0)
                     (message "LaTeX build failed; inspect diagnostics or the .log file"))))))

(defun my/latex-setup ()
  "Enable Texlab and inverse PDF search."
  (unless (or (file-remote-p default-directory) noninteractive)
    (unless (server-running-p) (server-start))
    (eglot-ensure)))

(add-hook 'bibtex-mode-hook #'eglot-ensure)

(provide 'my-latex)
;;; my-latex.el ends here
