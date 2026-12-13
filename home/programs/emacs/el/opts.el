;;; opts.el --- General Emacs options -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

(fido-vertical-mode 1)

;; change where file backups are created
(setq backup-directory-alist '(("." . "~/.emacs.d/backups")))

;; Keep auto-saves and session recovery lists outside the configuration checkout.
(require 'xdg)
(let ((directory (expand-file-name "emacs/auto-save/" (xdg-state-home))))
    (make-directory directory t)
    (setq auto-save-file-name-transforms `((".*" ,directory t))
          auto-save-list-file-prefix (expand-file-name ".saves-" directory)))

;; open a scratch buffer after startup instead of the splash screen
(setq initial-buffer-choice t)
