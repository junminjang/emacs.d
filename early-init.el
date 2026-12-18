;;; early-init.el --- -*- lexical-binding: t -*-

;; done in my-packages.el
(setq package-enable-at-startup nil)

;; for LSP
(setq gc-cons-threshold (* 64 1024 1024)
      read-process-output-max (* 4 1024 1024))

;; no startup flicker
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; keep frame size when fonts change
(setq frame-inhibit-implied-resize t
      frame-resize-pixelwise t)
