;;; early-init.el --- Initial frame appearance -*- lexical-binding: t; -*-

(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name)

;; Keep installed packages and archive metadata outside the stowed config.
(require 'xdg)
(setq package-user-dir (expand-file-name "emacs/elpa/" (xdg-data-home)))

;; Package installation can load Evil while compiling its dependents.
(setq evil-want-C-u-scroll t
      evil-want-keybinding nil
      evil-undo-system 'undo-redo)
