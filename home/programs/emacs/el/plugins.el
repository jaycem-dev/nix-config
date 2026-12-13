;;; plugins.el --- Emacs package configuration -*- lexical-binding: t; -*-

(use-package which-key
    :config
    (setq which-key-idle-delay 0.3
          which-key-separator " → "
          which-key-add-column-padding 5)
    (add-to-list 'which-key-replacement-alist '((nil . "\\`ignore\\'") . t))
    (which-key-mode 1))

(use-package magit
    :custom
    (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
    :bind ("C-x g" . magit-status))

(use-package doom-modeline
    :custom
    (nerd-icons-font-family "Symbols Nerd Font Mono")
    :config
    (doom-modeline-mode 1))

(use-package diredfl
    :hook (dired-mode . diredfl-mode))

(use-package nerd-icons-dired
    :hook (dired-mode . nerd-icons-dired-mode))

(use-package projectile
    :init
    (let ((directory (expand-file-name "emacs/projectile/" (xdg-state-home))))
        (make-directory directory t)
        (setq projectile-known-projects-file (expand-file-name "projectile-bookmarks.eld" directory)
              projectile-frecency-file (expand-file-name "projectile-frecency.eld" directory)))
    :config
    (projectile-mode 1))
