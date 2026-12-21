;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;;; general preferences
(setq inhibit-startup-echo-area-message "jay")
(setq initial-buffer-choice t) ; open scratch on startup
(setq use-dialog-box nil
      use-short-answers t)
(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(setq-default display-line-numbers-width 3)
(global-auto-revert-mode 1) ; auto update files
(electric-pair-mode 1)
(global-visual-line-mode 1) ; soft wrap
(pixel-scroll-precision-mode 1)
(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(save-place-mode 1)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

;;;; Local modules
;; Set the XDG paths before loading packages that use them.
(dolist (file '("state-files.el"
                "evil-binds.el"
                "terminal.el"
                "programming.el"
		"completion.el"
                "org.el"
                "agents.el"))
  (load (expand-file-name file user-emacs-directory) nil 'nomessage))

(use-package savehist
  :custom
  (history-length 200)
  :config
  (savehist-mode 1))

(use-package recentf
  :config
  (recentf-mode 1))

;;;; Theme
(add-to-list 'custom-theme-load-path (expand-file-name "themes" user-emacs-directory))
(load-theme 'noctalia t)

;;;; Display and mode line
(use-package colorful-mode
  :config
  (global-colorful-mode 1))

(use-package doom-modeline
  :custom
  (doom-modeline-check 'simple)
  (nerd-icons-font-family "Symbols Nerd Font Mono")
  :config
  (doom-modeline-mode 1))

;;;; RSS
(use-package elfeed
  :commands elfeed
  :custom
  (elfeed-feeds '("https://news.ycombinator.com/rss"
		  "https://www.phoronix.com/rss.php"
                  "https://lemmy.world/feeds/c/rssfeeds.xml?sort=New")))

;;;; Dired
(add-hook 'dired-mode-hook #'hl-line-mode)

(use-package dired
  :hook ((dired-mode . auto-revert-mode)
         (dired-mode . dired-hide-details-mode)
         (dired-mode . (lambda () (setq-local delete-by-moving-to-trash t))))
  :custom
  (dired-auto-revert-buffer #'dired-directory-changed-p)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-listing-switches "-Al --group-directories-first")
  (dired-create-empty-file-in-current-directory t)
  (dired-mark-region 'line)
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'always)
  :config
  (put 'dired-find-alternate-file 'disabled nil))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))
