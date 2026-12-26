;;; early-init.el --- Initial frame appearance -*- lexical-binding: t; -*-

(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name)

;; Package installation can load Evil while compiling its dependents.
(setq evil-want-C-u-scroll t
      evil-want-keybinding nil
      evil-undo-system 'undo-redo)
