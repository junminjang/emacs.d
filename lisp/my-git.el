;;; my-git.el --- Lightweight Git feedback and Magit -*- lexical-binding: t -*-

(use-package magit
  :commands (magit-status magit-diff-buffer-file magit-log-buffer-file)
  :bind (("C-x g" . magit-status))
  :custom
  (magit-display-buffer-function
   #'magit-display-buffer-same-window-except-diff-v1)
  (magit-diff-refine-hunk t)
  :config
  (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))

(use-package diff-hl
  :demand t
  :custom
  (diff-hl-disable-on-remote t)
  ;; staged changes leave the gutter
  (diff-hl-show-staged-changes nil)
  (diff-hl-flydiff-delay 0.3)
  (diff-hl-show-hunk-inline-smart-lines nil)
  (diff-hl-ask-before-revert-hunk t)
  :config
  ;; margin, since Nano's fringe is 1px
  (require 'diff-hl-margin)
  (setq diff-hl-margin-symbols-alist
        '((insert . "▎") (change . "▎") (delete . "▸")
          (unknown . "?") (ignored . " ") (reference . " ")))
  (diff-hl-margin-mode 1)
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)
  ;; click a marker for an inline diff
  (global-diff-hl-show-hunk-mouse-mode 1)
  (add-hook 'dired-mode-hook #'diff-hl-dired-mode))

(defun my/git-sidebar ()
  "Toggle a Magit status panel on the left of the current frame."
  (interactive)
  (if-let* ((window (get-window-with-predicate
                     (lambda (window)
                       (window-parameter window 'my/git-sidebar)))))
      (delete-window window)
    (require 'magit)
    (let ((magit-display-buffer-function
           (lambda (buffer)
             (let ((window
                    (display-buffer-in-side-window
                     buffer '((side . left) (slot . 0) (window-width . 0.35)
                              (window-parameters . ((my/git-sidebar . t)))))))
               ;; opened files go to the editing area
               (set-window-dedicated-p window t)
               window))))
      (call-interactively #'magit-status)
      ;; file names shown, diffs folded
      (magit-section-show-level-2-all))))

(defun my/git-graph ()
  "Show a colored commit graph for all local and remote references."
  (interactive)
  (require 'magit)
  (let ((directory default-directory))
    ;; not in the side panel
    (when (window-parameter (selected-window) 'window-side)
      (select-window (get-mru-window nil nil t)))
    (let ((default-directory directory))
      (magit-log-all '("--graph" "--decorate" "-n256")))))

(require 'transient)
(transient-define-prefix my/git-menu ()
  "Git actions for the current repository, file, or changed hunk."
  [["Repository / file"
    ("g" "Status (Magit)" magit-status)
    ("b" "Left status panel" my/git-sidebar)
    ("G" "Commit graph (all refs)" my/git-graph)
    ("d" "File diff" magit-diff-buffer-file)
    ("l" "File history" magit-log-buffer-file)]
   ["Changes at point"
    ("h" "Show inline diff" diff-hl-show-hunk)
    ("n" "Next change" diff-hl-next-hunk :transient t)
    ("p" "Previous change" diff-hl-previous-hunk :transient t)]
   ["Stage / undo"
    ("s" "Stage this hunk" diff-hl-stage-current-hunk)
    ("u" "Unstage whole file" diff-hl-unstage-file)
    ("r" "Revert this hunk" diff-hl-revert-hunk)]]
  ["Magit: TAB expand | s stage | u unstage | k discard | c commit | q back"])

(global-set-key (kbd "C-c g") #'my/git-menu)

(provide 'my-git)
;;; my-git.el ends here
