;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;; opts
(setq use-dialog-box nil
      use-short-answers t
      auto-save-default nil
      make-backup-files nil
      create-lockfiles nil
      display-line-numbers-type 'relative
      display-time-default-load-average nil
      display-line-numbers-current-absolute t)
(setq-default display-line-numbers-width 3)

;;; modes
(global-auto-revert-mode 1) ; auto update files
(global-hl-line-mode 1)
(electric-pair-mode 1)
(global-visual-line-mode 1) ; soft wrap
(pixel-scroll-precision-mode 1)
(save-place-mode 1)
(display-time-mode 1)
(display-battery-mode 1)
(savehist-mode 1)
(recentf-mode 1)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

;;; packages
(require 'package)
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq package-archive-priorities '(("gnu" . 30)
                                   ("nongnu" . 20)
                                   ("melpa-stable" . 10)
                                   ("melpa" . 0)))

;;; local modules
(dolist (file '("evil-binds.el"		
                "terminal.el"
                "programming.el"
		"completion.el"
                "org.el"
                "agents.el"))
  (load (expand-file-name file user-emacs-directory) nil 'nomessage))

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;; RSS
(use-package elfeed
  :ensure t
  :commands elfeed
  :custom
  (elfeed-feeds '("https://news.ycombinator.com/rss"
		  "https://www.phoronix.com/rss.php"
                  "https://lemmy.world/feeds/c/rssfeeds.xml?sort=New")))

(use-package dired
  :hook ((dired-mode . auto-revert-mode)
         (dired-mode . dired-hide-details-mode)
         (dired-mode . (lambda () (setq-local delete-by-moving-to-trash t))))
  :custom
  (dired-auto-revert-buffer #'dired-directory-changed-p)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-listing-switches "-Alh --group-directories-first --time-style=+%d-%b-%y")
  (dired-hide-details-preserved-columns '(5 6))
  (dired-create-empty-file-in-current-directory t)
  (dired-mark-region 'line)
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'always)
  :config
  (put 'dired-find-alternate-file 'disabled nil))

;;; UI
;; themes
(use-package modus-themes
  :config
  (setq modus-themes-italic-constructs t
	modus-themes-mixed-fonts t
	modus-themes-variable-pitch-ui t
	modus-themes-bold-constructs t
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
(use-package au-themes
  :ensure t)

;; icons
(use-package nerd-icons-dired
  :ensure t
  :hook (dired-mode . nerd-icons-dired-mode))

;; buffer colors preview
(use-package colorful-mode
  :ensure t
  :config
  (global-colorful-mode 1))

;; modeline
(use-package doom-modeline
  :ensure t
  :custom
  (doom-modeline-check 'simple)
  (doom-modeline-buffer-encoding 'nondefault)
  (nerd-icons-font-family "Symbols Nerd Font Mono")
  :config
  (doom-modeline-mode 1))
