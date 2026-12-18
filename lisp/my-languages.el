;;; my-languages.el --- Language modes and tree-sitter -*- lexical-binding: t -*-

(require 'use-package)

;; pinned to Emacs 30's ABI
(setq treesit-language-source-alist
      '((python "https://github.com/tree-sitter/tree-sitter-python" "v0.23.6")
        (rust   "https://github.com/tree-sitter/tree-sitter-rust"   "v0.23.2")))
;; grammars: M-x treesit-install-language-grammar
(use-package rust-mode
  :mode "\\.rs\\'")
(when (and (treesit-available-p) (treesit-language-available-p 'python))
  (add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode)))
(when (and (treesit-available-p) (treesit-language-available-p 'rust))
  (add-to-list 'major-mode-remap-alist '(rust-mode . rust-ts-mode)))

;; eglot already knows elm-language-server for this mode
(use-package elm-mode
  :hook (elm-mode . eglot-ensure))

;; goals show via ElDoc; C-h . keeps them open
(use-package nael
  :hook ((nael-mode . eglot-ensure)
         (nael-mode . abbrev-mode)
         (nael-mode . (lambda ()
                        (setq-local electric-pair-pairs
                                    (append '((?⟨ . ?⟩) (?⦃ . ?⦄))
                                            electric-pair-pairs))))))

(use-package rocq-mode
  :vc (:url "https://codeberg.org/jpoiret/rocq-mode.el.git"
       :rev :newest)
  :mode "\\.v\\'"
  :hook
  (rocq-mode . rocq-follow-viewport-mode)
  (rocq-mode . rocq-auto-goals-at-point-mode))

(provide 'my-languages)
;;; my-languages.el ends here
