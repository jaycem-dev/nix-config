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
      mouse-autoselect-window t
      display-time-default-load-average nil
      display-line-numbers-current-absolute t)
(setq-default display-line-numbers-width 3)
(setq-default indent-tabs-mode nil)
(setq custom-file (locate-user-emacs-file "custom.el"))

;;; modes
(global-auto-revert-mode 1) ; auto update files
(global-hl-line-mode 1)
(electric-pair-mode 1)
(global-visual-line-mode 1) ; soft wrap
(pixel-scroll-precision-mode 1)
(save-place-mode 1)
(display-time-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(repeat-mode 1)
(delete-selection-mode 1) ; typying replaces selection

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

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
  (modus-themes-load-theme 'modus-vivendi-tritanopia))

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

(defvar-keymap +agent-shell-map
  :prefix t
  "a" #'agent-shell
  "n" #'agent-shell-new-shell
  "b" #'agent-shell-switch-buffer
  "f" #'agent-shell-fork
  "o" #'agent-shell-attention-open-menu
  "d" #'agent-shell-attention-dashboard)

(keymap-global-set "C-c a" #'+agent-shell-map)

(defvar-keymap +code-map
  :prefix t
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
  "x" #'flymake-show-buffer-diagnostics)

(keymap-global-set "C-c c" #'+code-map)

;; TODO: Use the current window's buffer history instead of the frame's.
(keymap-global-set "C-c l" #'mode-line-other-buffer)

(defvar-keymap +notes-map
  :prefix t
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
  "v" #'org-search-view)

(keymap-global-set "C-c n" #'+notes-map)

(keymap-global-set "C-c p" #'+copy-project-relative-file-path)
(keymap-global-set "C-c P" #'+copy-file-path)
(keymap-global-set "C-c r" #'recentf-open)
(keymap-global-set "C-c T" #'ghostel)
(keymap-global-set "C-c x" #'scratch-buffer)

(defvar-keymap +search-map
  :prefix t
  "B" #'multi-isearch-buffers
  "i" #'imenu
  "u" #'ffap-menu
  "r" #'query-replace-regexp
  "m" #'bookmark-jump
  "d" #'dictionary-search)

(keymap-global-set "C-c s" #'+search-map)

(defvar-keymap +toggle-map
  :prefix t
  "TAB" #'tab-bar-mode
  "c" #'global-display-fill-column-indicator-mode
  "f" #'flymake-mode
  "l" #'display-line-numbers-mode
  "t" #'+toggle-ghostel
  "v" #'visible-mode
  "w" #'visual-line-mode)

(keymap-global-set "C-c t" #'+toggle-map)

(use-package which-key
  :config
  (setq which-key-idle-delay 0.5
        which-key-separator " → "
        which-key-prefix-prefix ""
        which-key-add-column-padding 5)
  (which-key-mode 1))

(defun +change-inner-scan-pair (position opening closing)
  "Find the OPENING and CLOSING around the delimiter at POSITION."
  (let* ((character (char-after position))
         (state (syntax-ppss position))
         (quote-p (eq opening closing))
         ;; A closing quote gets its opener from the parser's string state.
         (string-start (and quote-p (nth 3 state) (nth 8 state)))
         (from (or string-start position))
         (forward (eq (char-after from) opening)))
    (when (and (memq character (list opening closing))
               (not (nth 5 state))
               (if string-start forward (not (nth 8 state)))
               (or (not quote-p) string-start
                   (nth 3 (syntax-ppss (1+ position)))))
      (let* ((other (condition-case nil
                        (if forward
                            (scan-sexps from 1)
                          (scan-sexps (1+ from) -1))
                      (scan-error nil)))
             (start (if forward from other))
             (end (if forward other (1+ from))))
        (when (and start end
                   (eq (char-after start) opening)
                   (eq (char-before end) closing)
                   (or (not string-start) (= position (1- end))))
          (cons start (1- end)))))))

(defun +change-inner (opening)
  "Kill the contents of the innermost or nearest OPENING pair.
Use the mode's syntax for pairs around point or touching this line."
  (interactive (list (read-char-choice "Change inside: " '(?\" ?' ?\( ?\[ ?\{))))
  ;; TODO: Only single quotes may need special handling in Fundamental mode.
  (let* ((quote-p (eq (char-syntax opening) ?\"))
         (closing (if quote-p opening (matching-paren opening)))
         (origin (point))
         (line-start (line-beginning-position))
         (line-end (line-end-position))
         nearest distance)
    (unless closing
      (user-error "No delimiter syntax for %c in this mode" opening))
    (save-excursion
      (let* ((state (syntax-ppss origin))
             (candidates (if quote-p
                             (when (nth 3 state) (list (nth 8 state)))
                           (nth 9 state)))
             (delimiters (rx-to-string `(any ,opening ,closing))))
        (goto-char line-start)
        (while (re-search-forward delimiters line-end t)
          (push (match-beginning 0) candidates))
        (dolist (position candidates)
          (when-let* ((pair (+change-inner-scan-pair position opening closing)))
            (let ((gap (max 0 (- (car pair) origin) (- origin (cdr pair)))))
              (when (or (null nearest)
                        (< gap distance)
                        (and (= gap distance) (> (car pair) (car nearest))))
                (setq nearest pair
                      distance gap)))))))
    (unless nearest
      (user-error "No matching %c%c pair nearby" opening closing))
    (kill-region (1+ (car nearest)) (cdr nearest))
    (goto-char (1+ (car nearest)))))

(keymap-global-set "C-c i" #'+change-inner)

;;; local files
(load custom-file 'noerror 'nomessage)
(dolist (file '("terminal.el"
                "programming.el"
                "completion.el"
                "org.el"
                "agents.el"))
  (load (expand-file-name file user-emacs-directory) nil 'nomessage))
