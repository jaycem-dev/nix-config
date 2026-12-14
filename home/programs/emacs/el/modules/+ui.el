;;; +ui.el --- Display and mode line -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(global-visual-line-mode t) ; soft wrap
(scroll-bar-mode -1)
(setq use-dialog-box nil)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

(use-package colorful-mode
    :config
    (global-colorful-mode 1))

(use-package doom-modeline
    :custom
    (doom-modeline-check 'simple)
    (nerd-icons-font-family "Symbols Nerd Font Mono")
    :config
    (doom-modeline-mode 1))
