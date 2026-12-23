;;; early-init.el --- Initial frame appearance -*- lexical-binding: t; -*-

(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name)


;; Load the theme after the display is initialized, before the first frame.
(add-hook 'before-init-hook
          (lambda ()
            (add-to-list 'custom-theme-load-path
                         (expand-file-name "themes" user-emacs-directory))
            (load-theme 'noctalia t)))
