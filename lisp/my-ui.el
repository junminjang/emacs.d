;;; my-ui.el --- Modus colors with Nano layout and header -*- lexical-binding: t -*-

(defcustom my/theme 'modus-vivendi-tritanopia
  "Modus theme to use at startup.  Use `modus-themes-toggle' to switch live."
  :type '(choice (const modus-operandi-tinted) (const modus-vivendi-tinted)
                 (const modus-operandi) (const modus-vivendi))
  :group 'faces)

(setq nano-font-family-monospaced "Roboto Mono"
      nano-font-size 14
      modus-themes-to-toggle '(modus-operandi-tinted modus-vivendi-tinted))

(require 'nano-layout)
;; Modus before nano-faces
(mapc #'disable-theme custom-enabled-themes)
(load-theme my/theme t)
(require 'nano-faces)

(defun my/sync-nano-ui (&optional theme)
  "Match Nano's own faces to Modus without changing syntax faces."
  (when (or (null theme) (string-prefix-p "modus-" (symbol-name theme)))
    ;; palette works without a GUI frame
    (setq nano-color-foreground (modus-themes-get-color-value 'fg-main t)
          nano-color-background (modus-themes-get-color-value 'bg-main t)
          nano-color-highlight (modus-themes-get-color-value 'bg-hl-line t)
          nano-color-critical (modus-themes-get-color-value 'err t)
          nano-color-salient (modus-themes-get-color-value 'keyword t)
          nano-color-strong (modus-themes-get-color-value 'fg-main t)
          nano-color-popout (modus-themes-get-color-value 'string t)
          nano-color-subtle (modus-themes-get-color-value 'bg-mode-line-inactive t)
          nano-color-faded (modus-themes-get-color-value 'fg-dim t))
    (nano-faces)
    (set-face-attribute 'default nil
                        :family nano-font-family-monospaced
                        :height (* 10 nano-font-size))
    ;; mode line becomes a thin separator
    (set-face-attribute 'header-line nil
                        :inherit 'nano-face-header-default
                        :background nano-color-background
                        :foreground nano-color-foreground
                        :box nil :underline nil :overline nil)
    (dolist (face '(mode-line mode-line-active mode-line-inactive))
      (set-face-attribute face nil
                          :height 0.1 :box nil :overline nil
                          :foreground nano-color-background
                          :background nano-color-background
                          :underline nano-color-subtle))
    (dolist (face '(window-divider window-divider-first-pixel
                                   window-divider-last-pixel internal-border))
      (set-face-attribute face nil
                          :foreground nano-color-background
                          :background nano-color-background))
    (force-mode-line-update t)))

(add-hook 'enable-theme-functions #'my/sync-nano-ui)
(my/sync-nano-ui)
(require 'nano-modeline)

(defun my/center-frame (&optional frame)
  "Size FRAME to 75% x 85% of its monitor's work area and center it."
  (when (display-graphic-p frame)
    (pcase-let* ((frame (or frame (selected-frame)))
                 (`(,x ,y ,w ,h) (frame-monitor-workarea frame))
                 (outer-w (round (* w 0.75)))
                 (outer-h (round (* h 0.85)))
                 ;; set-frame-size sizes the text area only
                 (extra-w (- (frame-outer-width frame) (frame-text-width frame)))
                 (extra-h (- (frame-outer-height frame) (frame-text-height frame))))
      (set-frame-size frame (- outer-w extra-w) (- outer-h extra-h) t)
      (set-frame-position frame
                          (+ x (/ (- w outer-w) 2))
                          (+ y (/ (- h outer-h) 2))))))

;; Nano's 81x45 is reapplied after init
(add-hook 'window-setup-hook #'my/center-frame)

(require 'nano-splash)

(pixel-scroll-precision-mode 1)

;; Korean font
(when (and (eq system-type 'darwin) (display-graphic-p))
  (set-fontset-font t 'hangul (font-spec :family "Apple SD Gothic Neo")))

(provide 'my-ui)
;;; my-ui.el ends here
