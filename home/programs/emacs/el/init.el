;; init.el --- Emacs config -*- lexical-binding: t; -*-

;;;; Startup, state files and general preferences

(setq inhibit-startup-echo-area-message "jay")

(global-auto-revert-mode 1)
(electric-pair-mode 1)
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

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
	forge-database-file (expand-file-name "forge-database.sqlite" state-directory)
	save-place-file (expand-file-name "places.eld" state-directory)
        tramp-persistency-file-name (expand-file-name "tramp" state-directory)
        transient-history-file (expand-file-name "history.el" transient-directory)
        transient-levels-file (expand-file-name "levels.el" transient-directory)
        transient-values-file (expand-file-name "values.el" transient-directory)
        url-configuration-directory (expand-file-name "url/" state-directory)
        url-cache-directory (expand-file-name "emacs/url/" (xdg-cache-home)))
  (make-directory url-configuration-directory t))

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

;;;; Display and mode line

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(global-visual-line-mode t) ; soft wrap
(scroll-bar-mode -1)
(setq use-dialog-box nil
      use-short-answers t)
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

;;;; Evil and Evil Collection

(use-package evil
  :init
  (setq evil-want-C-u-scroll t
        evil-want-keybinding nil
        evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :custom
  (evil-collection-key-blacklist '("SPC"))
  :config
  (evil-collection-init))

(defun +leader-map (&optional parent)
  "Make a leader map where Escape cancels the prefix."
  (define-keymap :parent parent "<escape>" #'ignore))

(defun +leader-key (map key desc command)
  "Bind KEY in MAP to COMMAND with DESC as its which-key label."
  (when (keymapp command)
    (setq command (+leader-map command)))
  (define-key map (kbd key) (cons desc command)))

(defun +leader-prefix (map name prefix-map)
  "Bind PREFIX-MAP under the first letter of NAME in MAP."
  (+leader-key map (substring name 0 1) name prefix-map))

;;;; Ghostel terminal

(use-package ghostel
  :commands (ghostel ghostel-buffer-list))

(use-package ghostel-project
  :commands (ghostel-project ghostel-project-buffer-list))

(use-package evil-ghostel
  :after (evil ghostel)
  :hook (ghostel-mode . evil-ghostel-mode))

(defun +ghostel-spawn (&optional buffer-name)
  "Open a Ghostel terminal in the selected window, starting in home.
Reuse the terminal for BUFFER-NAME when given; otherwise start a fresh one."
  (require 'ghostel)
  (let ((ghostel-buffer-name (or buffer-name ghostel-buffer-name))
        (default-directory (expand-file-name "~/"))
        (display-buffer-alist nil))
    (ghostel (not buffer-name))))

(defun +hide-ghostel-side-window ()
  "Hide Ghostel side windows without moving focus from the minibuffer."
  (when (featurep 'ghostel)
    ;; `quit-window' can select the window that originally opened the split.
    (save-selected-window
      (dolist (buffer (ghostel-buffer-list))
        (when-let* ((window (get-buffer-window buffer)))
          (when (window-parameter window 'window-side)
            (quit-window nil window)))))))

(add-hook 'minibuffer-setup-hook #'+hide-ghostel-side-window)

(defun +open-ghostel ()
  "Open Ghostel in the current window, starting in home if needed."
  (interactive)
  (let ((default-directory (expand-file-name "~/"))
        (display-buffer-alist nil))
    (ghostel)))

(defun +toggle-ghostel ()
  "Toggle a Ghostel terminal for the current project or directory."
  (interactive)
  (let* ((project (project-current))
         (buffers (if project
                      (ghostel-project-buffer-list)
                    (ghostel-buffer-list))))
    (if-let* ((window (seq-some (lambda (buffer) (get-buffer-window buffer))
                                buffers)))
        (quit-window nil window)
      (if project
          (ghostel-project)
        (ghostel)))))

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

(load (expand-file-name "bindings.el" user-emacs-directory) nil 'nomessage)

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
         ([remap evil-show-marks] . consult-mark)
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

;;;; Projects, Git and language support

(use-package magit
  :demand t
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  :bind ("C-x g" . magit-status))

(use-package auth-source
  :custom
  (auth-sources '("~/.authinfo")))

(use-package forge
  :after magit
  :demand t)

(use-package project
  :custom
  (project-list-file (expand-file-name "emacs/projects.eld" (xdg-state-home)))
  (project-switch-commands #'project-dired)
  (project-ignore-buffer-conditions
   '("\\`[ *]" "\\`acp-client-stderr(" (derived-mode . special-mode)))
  (project-vc-extra-root-markers '(".projectile"))
  :config
  (when (file-directory-p "~/Projects/")
    (project-remember-projects-under "~/Projects/")))

(defun +switch-project-buffer ()
  "Switch buffers in the current project, or globally outside a project."
  (interactive)
  (call-interactively (if (project-current)
                          #'project-switch-to-buffer
                        #'switch-to-buffer)))

;; Use Nix-managed grammars with Emacs's built-in Tree-sitter modes.
(require 'treesit)
(when (treesit-available-p)
  (setopt treesit-auto-install-grammar 'never
          ;; `sh-mode' also handles Zsh and other non-Bash shells.
          treesit-enabled-modes (delq 'bash-ts-mode (mapcar #'cdr treesit-major-mode-remap-alist)))
  (when (treesit-language-available-p 'bash)
    (add-to-list 'interpreter-mode-alist '("bash" . bash-ts-mode))
    (add-to-list 'auto-mode-alist '("\\.\\(?:sh\\|bash\\)\\'\\|/\\.bashrc\\'" . bash-ts-mode)))
  (when (treesit-language-available-p 'gomod)
    (add-to-list 'auto-mode-alist '("/go\\.mod\\'" . go-mod-ts-mode)))
  (when (treesit-language-available-p 'gowork)
    (add-to-list 'auto-mode-alist '("/go\\.work\\'" . go-work-ts-mode)))
  (when (and (treesit-language-available-p 'markdown)
             (treesit-language-available-p 'markdown-inline))
    (autoload 'markdown-ts-mode "markdown-ts-mode" nil t)
    (add-to-list 'auto-mode-alist '("\\.\\(?:md\\|markdown\\)\\'" . markdown-ts-mode))))

(use-package apheleia
  :config
  (setf (alist-get 'oxfmt apheleia-formatters) '("oxfmt" "--stdin-filepath" filepath))
  (setq apheleia-mode-alist '((emacs-lisp-mode . lisp-indent)))
  (dolist (entry '((stylua lua-mode lua-ts-mode)
                   (nixfmt nix-mode nix-ts-mode)
                   (oxfmt js-mode js-ts-mode js-jsx-mode js-ts-jsx-mode
                          typescript-mode typescript-ts-mode tsx-ts-mode
                          json-mode js-json-mode json-ts-mode jsonc-mode "\\.jsonc\\'"
                          yaml-mode yaml-ts-mode toml-mode toml-ts-mode
                          html-mode html-ts-mode mhtml-mode mhtml-ts-mode
                          css-mode css-ts-mode scss-mode scss-ts-mode
                          markdown-mode markdown-ts-mode gfm-mode)))
    (dolist (mode (cdr entry))
      (push (cons mode (car entry)) apheleia-mode-alist)))
  (apheleia-global-mode 1))

(use-package eglot
  :commands (eglot-code-actions eglot-find-implementation
				eglot-code-action-organize-imports eglot-rename eglot-find-typeDefinition)
  ;; These servers are installed by home/programs/dev.nix.
  :hook ((nix-ts-mode lua-mode lua-ts-mode bash-ts-mode
		      html-mode html-ts-mode mhtml-mode mhtml-ts-mode
		      css-mode css-ts-mode js-json-mode json-ts-mode) . eglot-ensure)
  :config
  ;; Backport upstream Eglot's Flymake exemption for Emacs 31.1 so diagnostics
  ;; work without trusting the entire project.
  (put 'eglot-flymake-backend 'flymake-always-safe t)
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nixd")))
  (add-to-list 'eglot-server-programs
               '((html-mode (html-ts-mode :language-id "html")
			    (mhtml-mode :language-id "html")
			    (mhtml-ts-mode :language-id "html"))
                 . ("vscode-html-language-server" "--stdio"))))

(use-package flymake
  :commands flymake-show-buffer-diagnostics)

(use-package nix-ts-mode
  :mode "\\.nix\\'")

(defun +eval-elisp-buffer-or-region ()
  "Evaluate the active region or the current Emacs Lisp buffer."
  (interactive)
  (unless (derived-mode-p 'emacs-lisp-mode 'lisp-interaction-mode)
    (user-error "This command evaluates Emacs Lisp buffers"))
  (if (use-region-p)
      (eval-region (region-beginning) (region-end))
    (eval-buffer)))

(load (expand-file-name "org.el" user-emacs-directory) nil 'nomessage)

;;;; RSS

(use-package elfeed
  :commands elfeed
  :custom
  (elfeed-db-directory (expand-file-name "emacs/elfeed/" (xdg-state-home)))
  (elfeed-feeds '("https://news.ycombinator.com/rss"
		  "https://www.phoronix.com/rss.php"
                  "https://lemmy.world/feeds/c/rssfeeds.xml?sort=New")))

;;;; Agent Shell

(use-package shell-maker
  :defer t
  :custom
  (shell-maker-root-path (expand-file-name "emacs/shell-maker/" (xdg-state-home))))

(use-package agent-shell
  :commands (agent-shell agent-shell-new-shell agent-shell-switch-buffer
			 agent-shell-set-session-model agent-shell-fork)
  :custom
  (agent-shell-context-sources nil)
  (agent-shell-session-restore-verbosity 'full)
  (agent-shell-dot-subdir-function
   (lambda (subdir)
     (let ((project-id (secure-hash 'sha256 (agent-shell-cwd))))
       (expand-file-name (concat "emacs/agent-shell/" project-id "/" subdir)
                         (xdg-state-home)))))
  (agent-shell-session-choices-function
   (lambda (choices)
     ;; The generic shell switcher can jump to an unrelated project.
     (if (project-current)
         (seq-remove (lambda (choice) (eq (cdr choice) :other-shell)) choices)
       choices)))
  :config
  (require 'agent-shell-opencode)
  (setopt agent-shell-preferred-agent-config
          (agent-shell-opencode-make-agent-config)))

(use-package agent-shell-attention
  :commands (agent-shell-attention-open-menu agent-shell-attention-dashboard)
  :after agent-shell
  :demand t
  :custom
  (agent-shell-attention-notify-function #'agent-shell-attention-notify-default)
  :config
  (agent-shell-attention-mode 1))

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
  (evil-define-key '(normal visual) dired-mode-map
    (kbd "m") #'dired-mark
    (kbd "M") #'dired-unmark-all-marks)

  (evil-define-key 'normal dired-mode-map
    (kbd "<left>") #'dired-up-directory
    (kbd "<right>") #'dired-find-file
    (kbd "a") #'dired-create-empty-file
    (kbd "A") #'dired-create-directory
    (kbd "y") #'dired-do-copy
    (kbd "r") #'dired-do-rename
    (kbd "d") #'dired-do-delete
    (kbd "TAB") #'dired-hide-details-mode))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))
