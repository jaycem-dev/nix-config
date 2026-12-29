;;; early-init.el --- Initial frame appearance -*- lexical-binding: t; -*-

;; avoid flashbang on startup
(setf (alist-get 'background-color initial-frame-alist) "#000000"
      (alist-get 'foreground-color initial-frame-alist) "#ffffff")

(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)

(setq package-enable-at-startup nil
      inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name)
