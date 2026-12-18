;;; my-windows.el --- Window menu, selection and undo -*- lexical-binding: t -*-

(require 'use-package)

(use-package ace-window
  :bind ("M-o" . ace-window)
  :custom
  (aw-scope 'frame)
  :config
  (set-face-attribute 'aw-leading-char-face nil :height 2.0 :weight 'bold))

(use-package winner
  :ensure nil
  :demand t
  :bind (("C-c <left>" . winner-undo)
         ("C-c <right>" . winner-redo))
  :config
  (winner-mode 1))

(defcustom my/window-resize-step 5
  "Columns or lines one resize key press in `my/window-menu' moves an edge."
  :type 'natnum
  :group 'windows)

(defmacro my/window--safely (&rest body)
  "Run BODY, showing an error as a message so the window menu stays open."
  (declare (indent 0))
  `(condition-case err
       (progn ,@body)
     (error (message "%s" (error-message-string err)))))

(defun my/window--select (direction)
  "Select the window in DIRECTION (left, right, above or below), if any."
  (if-let* ((window (window-in-direction direction)))
      (select-window window)
    (message "No window %s" direction)))

(defun my/window--resize (delta horizontal)
  "Resize the selected window by DELTA steps, sideways if HORIZONTAL."
  ;; clamp instead of erroring
  (let ((delta (window-resizable nil (* delta my/window-resize-step) horizontal)))
    (if (zerop delta)
        (message "No room to resize in that direction")
      (window-resize nil delta horizontal))))

(defun my/window-split-right ()
  "Split the selected window into left and right halves."
  (interactive)
  (my/window--safely (split-window-right)))

(defun my/window-split-below ()
  "Split the selected window into top and bottom halves."
  (interactive)
  (my/window--safely (split-window-below)))

(defun my/window-close ()
  "Close the selected window; its buffer stays open."
  (interactive)
  (my/window--safely (delete-window)))

(defun my/window-only ()
  "Close every other window, keeping the selected one."
  (interactive)
  (my/window--safely (delete-other-windows)))

(defun my/window-left () "Select the window to the left." (interactive)
       (my/window--select 'left))
(defun my/window-right () "Select the window to the right." (interactive)
       (my/window--select 'right))
(defun my/window-up () "Select the window above." (interactive)
       (my/window--select 'above))
(defun my/window-down () "Select the window below." (interactive)
       (my/window--select 'below))

(defun my/window-narrower () "Make the selected window narrower." (interactive)
       (my/window--resize -1 t))
(defun my/window-wider () "Make the selected window wider." (interactive)
       (my/window--resize 1 t))
(defun my/window-shorter () "Make the selected window shorter." (interactive)
       (my/window--resize -1 nil))
(defun my/window-taller () "Make the selected window taller." (interactive)
       (my/window--resize 1 nil))

;; every action keeps the menu open
(require 'transient)
(transient-define-prefix my/window-menu ()
  "Split, select, resize and restore windows."
  [["Split / close"
    ("v" "Split left | right" my/window-split-right :transient t)
    ("s" "Split top / bottom" my/window-split-below :transient t)
    ("d" "Close this window" my/window-close :transient t)
    ("o" "Keep only this window" my/window-only :transient t)]
   ["Go to window"
    ("<left>" "Left" my/window-left :transient t)
    ("<right>" "Right" my/window-right :transient t)
    ("<up>" "Above" my/window-up :transient t)
    ("<down>" "Below" my/window-down :transient t)]
   ["Resize this window"
    ("S-<left>" "Narrower" my/window-narrower :transient t)
    ("S-<right>" "Wider" my/window-wider :transient t)
    ("S-<up>" "Shorter" my/window-shorter :transient t)
    ("S-<down>" "Taller" my/window-taller :transient t)]
   ["Layout"
    ("=" "Make all sizes equal" balance-windows :transient t)
    ("u" "Undo last layout change" winner-undo :transient t)
    ("q" "Done" transient-quit-one)]])

(global-set-key (kbd "C-c w") #'my/window-menu)

(provide 'my-windows)
;;; my-windows.el ends here
