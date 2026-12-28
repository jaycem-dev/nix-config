;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;; packages
(require 'package)
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq package-archive-priorities '(("gnu" . 30)
                                   ("nongnu" . 20)
                                   ("melpa-stable" . 10)
                                   ("melpa" . 0)))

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
(repeat-mode 1)
(indent-tabs-mode -1)
(delete-selection-mode 1) ; typying replaces selection

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)



;;; local modules
(dolist (file '("terminal.el"
		;;"evil-binds.el"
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
  (elfeed-feeds '(("https://hnrss.org/frontpage" tech forums)
		  ("https://www.phoronix.com/rss.php" foss news)
		  ;; emacs/neovim
		  ("https://lemmy.ml/feeds/c/emacs.xml?sort=Hot" emacs forums)
		  ("https://programming.dev/feeds/c/emacs.xml?sort=Hot" emacs forums)
		  ("https://programming.dev/feeds/c/neovim.xml?sort=Hot" neovim forums)
		  ("https://protesilaos.com/codelog.xml" emacs blog)
		  ("https://sachachua.com/blog/feed/" emacs blog)
		  ;; linux
		  ("https://lemmy.ml/feeds/c/nixos.xml?sort=Hot" nix forums)
		  ("https://lemmy.ml/feeds/c/linux.xml?sort=Hot" emacs forums)
		  ("https://programming.dev/feeds/c/nix.xml?sort=Hot" nix forums)
                  ("https://programming.dev/feeds/c/linux.xml?sort=Hot" nix forums)
                  ("https://lemmy.world/feeds/c/linux.xml?sort=Hot" privacy forums)
                  ;; privacy
		  ("https://lemmy.ml/feeds/c/privacy.xml?sort=Hot" privacy forums)
		  ("https://programming.dev/feeds/c/privacy.xml?sort=Hot" privacy forums)
		  ("https://lemmy.world/feeds/c/privacy.xml?sort=Hot" privacy forums)
		  ("https://lemmy.ml/feeds/c/privacyguides.xml?sort=Hot" privacy forums)
		  ("https://lemmy.world/feeds/c/proton.xml?sort=Hot" privacy forums)	
		  )))


(use-package dired
  :bind (:map dired-mode-map
              ("<left>" . dired-up-directory)
              ("<right>" . dired-find-alternate-file)
              ("RET" . dired-find-alternate-file)
              ("<return>" . dired-find-alternate-file)
              ("C-RET" . dired-do-open)
              ("C-<return>" . dired-do-open))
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
  :ensure t ; Built-in Modus isn't on load-path.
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

;;; binds
(autoload 'agent-shell-attention-open-menu "agent-shell-attention" nil t)

(defun +copy-file-path (&optional relative)
  "Copy the current file's path.  If RELATIVE, use the project root."
  (interactive)
  (let ((path (buffer-file-name (buffer-base-buffer))))
    (unless path
      (user-error "Current buffer is not visiting a file"))
    (when relative
      (let ((project (project-current nil (file-name-directory path))))
        (unless project
          (user-error "Current file is not in a project"))
        (setq path (file-relative-name path (project-root project)))))
    (kill-new path)
    (message "Copied path: %s" path)))

(defun +copy-project-relative-file-path ()
  "Copy the current file's path relative to the project root."
  (interactive)
  (+copy-file-path t))

;; vim like half page up|down instead of full page
(require 'view)
(setopt scroll-preserve-screen-position 'always)
(keymap-global-set "C-v" #'View-scroll-half-page-forward)
(keymap-global-set "M-v" #'View-scroll-half-page-backward)

(keymap-global-set "C-c a"
		   (define-keymap
		     "a" #'agent-shell
		     "n" #'agent-shell-new-shell
		     "b" #'agent-shell-switch-buffer
		     "f" #'agent-shell-fork
		     "o" #'agent-shell-attention-open-menu
		     "d" #'agent-shell-attention-dashboard))

(keymap-global-set "C-c c"
		   (define-keymap
		     "a" #'eglot-code-actions
		     "c" #'compile
		     "C" #'recompile
		     "d" #'xref-find-definitions
		     "D" #'xref-find-references
		     "e" #'elisp-eval-region-or-buffer
		     "f" #'apheleia-format-buffer
		     "F" #'eglot-format
		     "i" #'eglot-find-implementation
		     "k" #'eldoc-doc-buffer
		     "o" #'eglot-code-action-organize-imports
		     "r" #'eglot-rename
		     "t" #'eglot-find-typeDefinition
		     "w" #'delete-trailing-whitespace
		     "x" #'flymake-show-buffer-diagnostics))

;; TODO: Use the current window's buffer history instead of the frame's.
(keymap-global-set "C-c l" #'mode-line-other-buffer)

(keymap-global-set "C-c n"
		   (define-keymap
		     "a" #'org-agenda
		     "C" #'org-clock-cancel
		     "f" #'+org-find-note
		     "d" #'+org-browse-notes
		     "l" #'org-store-link
		     "m" #'org-tags-view
		     "n" #'org-capture
		     "N" #'org-capture-goto-target
		     "o" #'org-clock-goto
		     "t" #'org-todo-list
		     "v" #'org-search-view))

(keymap-global-set "C-c p" #'+copy-project-relative-file-path)
(keymap-global-set "C-c P" #'+copy-file-path)
(keymap-global-set "C-c r" #'recentf-open)
(keymap-global-set "C-c T" #'+open-ghostel)
(keymap-global-set "C-c x" #'scratch-buffer)

(keymap-global-set "C-c s"
		   (define-keymap
		     "B" #'multi-isearch-buffers
		     "D" #'rgrep
		     "i" #'imenu
		     "L" #'ffap-menu
		     "m" #'bookmark-jump
		     "p" #'project-find-regexp
		     "S" #'isearch-forward-symbol-at-point
		     "t" #'dictionary-search))

(keymap-global-set "C-c t"
		   (define-keymap
		     "TAB" #'tab-bar-mode
		     "c" #'global-display-fill-column-indicator-mode
		     "f" #'flymake-mode
		     "l" #'display-line-numbers-mode
		     "t" #'+toggle-ghostel
		     "v" #'visible-mode
		     "w" #'visual-line-mode))

(use-package which-key
  :config
  (setq which-key-idle-delay 0.5
        which-key-separator " → "
        which-key-add-column-padding 5)
  (which-key-mode 1))
