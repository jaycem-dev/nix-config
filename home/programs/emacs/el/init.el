;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;;; general preferences
(setq inhibit-startup-echo-area-message "jay")
(setq initial-buffer-choice t) ; open scratch on startup
(setq use-dialog-box nil
      use-short-answers t)
(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(global-auto-revert-mode 1) ; auto update files
(electric-pair-mode 1)
(global-visual-line-mode 1) ; soft wrap
(scroll-bar-mode -1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

;; Fundamental mode doesn't run its own mode hook.
(add-hook 'after-change-major-mode-hook
          (lambda ()
            (when (eq major-mode 'fundamental-mode)
              (display-line-numbers-mode 1))))

;;;; Local modules
;; Set the XDG paths before loading packages that use them.
(dolist (file '("state-files.el"
                "evil-binds.el"
                "terminal.el"
                "programming.el"
                "org.el"
                "agents.el"))
  (load (expand-file-name file user-emacs-directory) nil 'nomessage))

(save-place-mode 1)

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
  :config
  (global-colorful-mode 1))

(use-package doom-modeline
  :custom
  (doom-modeline-check 'simple)
  (nerd-icons-font-family "Symbols Nerd Font Mono")
  :config
  (doom-modeline-mode 1))

;;;; File-path commands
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

;;;; Completion
;; Let Fido show candidates without eagerly opening a second completions window.
(setopt completion-eager-display nil)
(fido-vertical-mode 1)

;; Follow Stylix's base0D accent while keeping the row highlight.
(custom-set-faces
 '(icomplete-selected-match ((t (:inherit (font-lock-function-name-face highlight))))))

(keymap-set icomplete-fido-mode-map "SPC" #'self-insert-command)

;; Fido resets completion styles on entry. Use Orderless for multi-term searches.
(use-package orderless
  :demand t
  :hook (icomplete-minibuffer-setup . +fido-completion-styles)
  :preface
  (defun +fido-completion-styles ()
    (setq-local completion-flex-nospace t
                completion-styles '(orderless flex)
                completion-category-defaults nil)))

(use-package consult
  :commands (consult-line consult-line-multi consult-ripgrep
			  consult-yank-from-kill-ring)
  :bind (([remap bookmark-jump] . consult-bookmark)
         ([remap goto-line] . consult-goto-line)
         ([remap imenu] . consult-imenu)
         ([remap Info-search] . consult-info)
         ([remap load-theme] . consult-theme)
         ([remap locate] . consult-locate)
         ([remap recentf-open-files] . consult-recent-file)
         ([remap switch-to-buffer] . consult-buffer)
         ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
         ([remap switch-to-buffer-other-frame] . consult-buffer-other-frame)
         ([remap yank-pop] . consult-yank-pop)))

(defun +search-open-buffers ()
  "Search lines in all open buffers."
  (interactive)
  (consult-line-multi t))

(defun +search-buffer-symbol ()
  "Search the current buffer, starting with the symbol at point."
  (interactive)
  (consult-line (thing-at-point 'symbol t)))

(defun +search-project-symbol ()
  "Search project files, starting with the symbol at point."
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (consult-ripgrep nil (when symbol (regexp-quote symbol)))))

(defun +search-directory ()
  "Search files recursively under a directory."
  (interactive)
  (consult-ripgrep (read-directory-name "Search directory: " nil nil t)))

;; Some terminals report Ctrl+Space as C-@.
(keymap-global-set "C-SPC" #'completion-at-point)
(keymap-global-set "C-@" #'completion-at-point)

(defun +highlight-completion-row (rendered)
  "Extend Icomplete's selection face across the selected row in RENDERED."
  (when-let* ((selected (text-property-any 0 (length rendered) 'icomplete-selected t rendered))
              (newline (string-search "\n" rendered selected)))
    (let ((start (1+ (or (cl-position ?\n rendered :end selected :from-end t) -1))))
      (add-face-text-property start (1+ newline)
                              '(:inherit icomplete-selected-match :extend t)
                              t rendered)))
  rendered)

(advice-add 'icomplete--render-vertical :filter-return #'+highlight-completion-row)

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-auto-delay 0.24)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  (corfu-count 16)
  (corfu-max-width 120)
  (corfu-on-exact-match nil)
  (global-corfu-minibuffer nil)
  :config
  (global-corfu-mode 1))

(use-package corfu-popupinfo
  :after corfu
  :custom
  (corfu-popupinfo-delay '(0.5 . 1.0))
  :config
  (keymap-set corfu-popupinfo-map "C-h" #'corfu-popupinfo-toggle)
  (corfu-popupinfo-mode 1))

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
  (dired-recursive-deletes 'always))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))
