;;; +defaults.el --- Startup, state files and general preferences -*- lexical-binding: t; -*-

(setq inhibit-startup-echo-area-message "jay")

(global-auto-revert-mode 1)

;; Display terminals in a bottom side window.
(add-to-list 'display-buffer-alist
             '("\\`\\*.*ghostel.*\\*" (display-buffer-in-side-window)
               (side . bottom)
               (window-height . 0.3)))

;; Keep generated Emacs files in XDG state.
(require 'xdg)
(let* ((state-directory (expand-file-name "emacs/" (xdg-state-home)))
       (auto-save-directory (expand-file-name "auto-save/" state-directory))
       (backup-directory (expand-file-name "backups/" state-directory))
       (transient-directory (expand-file-name "transient/" state-directory)))
    (make-directory auto-save-directory t)
    (setq backup-directory-alist `(("." . ,backup-directory))
          auto-save-file-name-transforms `((".*" ,auto-save-directory t))
          auto-save-list-file-prefix (expand-file-name ".saves-" auto-save-directory)
          bookmark-default-file (expand-file-name "bookmarks.eld" state-directory)
          custom-file null-device
          desktop-dirname state-directory
          desktop-path (list state-directory)
          save-place-file (expand-file-name "places.eld" state-directory)
          transient-history-file (expand-file-name "history.el" transient-directory)
          transient-levels-file (expand-file-name "levels.el" transient-directory)
          transient-values-file (expand-file-name "values.el" transient-directory)))

(save-place-mode 1)

;; open a scratch buffer after startup instead of the splash screen
(setq initial-buffer-choice t)

(use-package savehist
    :custom
    (savehist-file (expand-file-name "emacs/history" (xdg-state-home)))
    (history-length 200)
    :config
    (savehist-mode 1))

(use-package recentf
    :custom
    (recentf-save-file (expand-file-name "emacs/recentf" (xdg-state-home)))
    :config
    (recentf-mode 1))
