;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;;; general preferences
(setq use-dialog-box nil
      use-short-answers t
      auto-save-default nil
      make-backup-files nil
      create-lockfiles nil
      display-line-numbers-type 'relative
      display-time-default-load-average nil
      display-line-numbers-current-absolute t)
(setq-default display-line-numbers-width 3)
(global-auto-revert-mode 1) ; auto update files
(electric-pair-mode 1)
(global-visual-line-mode 1) ; soft wrap
(global-hl-line-mode 1) 
(pixel-scroll-precision-mode 1)
(save-place-mode 1)
(display-time-mode 1)
(display-battery-mode 1)


(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

;;;; Customize
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;;; Packages
(require 'package)
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq package-archive-priorities '(("gnu" . 30)
                                   ("nongnu" . 20)
                                   ("melpa-stable" . 10)
                                   ("melpa" . 0)))

;;;; Local modules
(dolist (file '("evil-binds.el"		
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

;;;; Display and mode line
(use-package colorful-mode
  :ensure t
  :config
  (global-colorful-mode 1))

(use-package doom-modeline
  :ensure t
  :custom
  (doom-modeline-check 'simple)
  (doom-modeline-buffer-encoding 'nondefault)
  (nerd-icons-font-family "Symbols Nerd Font Mono")
  :config
  (doom-modeline-mode 1))

;;;; RSS
(use-package elfeed
  :ensure t
  :commands elfeed
  :custom
  (elfeed-feeds '("https://news.ycombinator.com/rss"
		  "https://www.phoronix.com/rss.php"
                  "https://lemmy.world/feeds/c/rssfeeds.xml?sort=New")))
(use-package modus-themes
  :config
  (setq modus-themes-italic-constructs t
	modus-themes-mixed-fonts t
	modus-themes-variable-pitch-ui t
	modus-themes-bold-constructs t
	modus-themes-completions '((t . (bold)))
	modus-themes-prompts '(bold)
	modus-themes-headings '((1 . (bold 1.5))
				(2 . (bold 1.4))
				(3 . (bold 1.3))
				(agenda-structure . (variable-pitch light 2.2))
				(agenda-date . (variable-pitch regular 1.3))
				(t . (bold 1.2))))
  (modus-themes-include-derivatives-mode 1)
  (modus-themes-load-theme 'modus-vivendi))

(use-package ef-themes
  :ensure t)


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
  :ensure t
  :hook (dired-mode . nerd-icons-dired-mode))
