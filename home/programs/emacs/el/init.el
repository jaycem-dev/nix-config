;;; init.el --- Emacs config -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

;; Use Doom's Escape binding in the minibuffer, including Fido completion.
(fido-vertical-mode 1)
(dolist (map (list minibuffer-local-map
                   minibuffer-local-ns-map
                   minibuffer-local-completion-map
                   minibuffer-local-must-match-map
                   minibuffer-local-isearch-map
                   read-expression-map
                   icomplete-fido-mode-map))
    (define-key map [escape] #'abort-recursive-edit))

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

(defun +leader-key (map key desc command)
    "Bind KEY in MAP to COMMAND with DESC as its which-key label."
    (define-key map (kbd key) (cons desc command)))

(defun +leader-prefix (map name prefix-map)
    "Bind PREFIX-MAP under the first letter of NAME in MAP."
    (+leader-key map (substring name 0 1) name prefix-map))

(defun +eval-elisp-buffer-or-region ()
    "Evaluate the active region or the current Emacs Lisp buffer."
    (interactive)
    (unless (derived-mode-p 'emacs-lisp-mode 'lisp-interaction-mode)
        (user-error "This command evaluates Emacs Lisp buffers"))
    (if (use-region-p)
        (eval-region (region-beginning) (region-end))
        (eval-buffer)))

(use-package evil
    :init
    (setq evil-want-C-u-scroll t
          evil-want-keybinding nil)
    :config
    (evil-mode 1)
    (evil-define-key 'normal 'global (kbd "gcc") #'comment-line)
    (evil-define-key 'visual 'global (kbd "gc") #'comment-or-uncomment-region)
    (evil-set-leader '(normal visual) (kbd "SPC"))
    (let ((leader-map (make-sparse-keymap))
          (buffer-map (make-sparse-keymap))
          (code-map (make-sparse-keymap))
          (project-map (make-sparse-keymap))
          (git-map (make-sparse-keymap)))
        ;; <leader> b --- buffer
        (+leader-key buffer-map "[" "Previous buffer" #'previous-buffer)
        (+leader-key buffer-map "]" "Next buffer" #'next-buffer)
        (+leader-key buffer-map "b" "Switch buffer" #'switch-to-buffer)
        (+leader-key buffer-map "c" "Clone buffer" #'clone-indirect-buffer)
        (+leader-key buffer-map "C" "Clone buffer in other window" #'clone-indirect-buffer-other-window)
        (+leader-key buffer-map "d" "Kill buffer" #'kill-current-buffer)
        (+leader-key buffer-map "i" "List buffers" #'ibuffer)
        (+leader-key buffer-map "k" "Kill buffer" #'kill-current-buffer)
        (+leader-key buffer-map "l" "Switch to last buffer" #'evil-switch-to-windows-last-buffer)
        (+leader-key buffer-map "m" "Set bookmark" #'bookmark-set)
        (+leader-key buffer-map "M" "Delete bookmark" #'bookmark-delete)
        (+leader-key buffer-map "n" "Next buffer" #'next-buffer)
        (+leader-key buffer-map "N" "New empty buffer" #'evil-buffer-new)
        (+leader-key buffer-map "p" "Previous buffer" #'previous-buffer)
        (+leader-key buffer-map "r" "Revert buffer" #'revert-buffer)
        (+leader-key buffer-map "R" "Rename buffer" #'rename-buffer)
        (+leader-key buffer-map "s" "Save buffer" #'basic-save-buffer)
        (+leader-key buffer-map "S" "Save all buffers" #'evil-write-all)
        (+leader-key buffer-map "z" "Bury buffer" #'bury-buffer)

        ;; <leader> p --- project (Doom's projectile binds)
        (+leader-key project-map "!" "Run cmd in project root" #'projectile-run-shell-command-in-root)
        (+leader-key project-map "&" "Async cmd in project root" #'projectile-run-async-shell-command-in-root)
        (+leader-key project-map "a" "Add new project" #'projectile-add-known-project)
        (+leader-key project-map "b" "Switch to project buffer" #'projectile-switch-to-buffer)
        (+leader-key project-map "c" "Compile in project" #'projectile-compile-project)
        (+leader-key project-map "C" "Repeat last command" #'projectile-repeat-last-command)
        (+leader-key project-map "d" "Remove known project" #'projectile-remove-known-project)
        (+leader-key project-map "e" "Edit project .dir-locals" #'projectile-edit-dir-locals)
        (+leader-key project-map "f" "Find file in project" #'projectile-find-file)
        (+leader-key project-map "g" "Configure project" #'projectile-configure-project)
        (+leader-key project-map "i" "Invalidate project cache" #'projectile-invalidate-cache)
        (+leader-key project-map "k" "Kill project buffers" #'projectile-kill-buffers)
        (+leader-key project-map "o" "Find sibling file" #'find-sibling-file)
        (+leader-key project-map "p" "Switch project" #'projectile-switch-project)
        (+leader-key project-map "r" "Find recent project files" #'projectile-recentf)
        (+leader-key project-map "R" "Run project" #'projectile-run-project)
        (+leader-key project-map "s" "Save project files" #'projectile-save-project-buffers)
        (+leader-key project-map "T" "Test project" #'projectile-test-project)
        (+leader-key code-map "e" "Evaluate buffer or region" #'+eval-elisp-buffer-or-region)
        (+leader-key git-map "g" "Magit status" #'magit-status)
        (+leader-prefix leader-map "buffers" buffer-map)
        (+leader-prefix leader-map "code" code-map)
        (+leader-prefix leader-map "project" project-map)
        (+leader-prefix leader-map "git" git-map)
        (dolist (map (list leader-map buffer-map code-map project-map git-map))
            (+leader-key map "<escape>" "ignore" #'ignore))
        (evil-define-key '(normal visual) 'global (kbd "<leader>") leader-map)))

(use-package evil-collection
    :after evil
    :custom
    (evil-collection-key-blacklist '("SPC"))
    :config
    (evil-collection-init))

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

(use-package projectile
    :init
    (let ((directory (expand-file-name "emacs/projectile/" (xdg-state-home))))
        (make-directory directory t)
        (setq projectile-known-projects-file (expand-file-name "projectile-bookmarks.eld" directory)
              projectile-frecency-file (expand-file-name "projectile-frecency.eld" directory)))
    :config
    (projectile-mode 1))
