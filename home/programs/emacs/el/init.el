;;; init.el --- Emacs config -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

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

;; open a scratch buffer after startup instead of the splash screen
(setq initial-buffer-choice t)

(defun +leader-key (map key desc command)
    "Bind KEY in MAP to COMMAND with DESC as its which-key label."
    (define-key map (kbd key) (cons desc command)))

(use-package evil
    :config
    (evil-mode 1)
    (evil-set-leader '(normal visual) (kbd "SPC"))
    (let ((leader-map (make-sparse-keymap))
          (project-map (make-sparse-keymap))
          (git-map (make-sparse-keymap)))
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
        (+leader-key git-map "g" "Magit status" #'magit-status)
        (+leader-key leader-map "p" "project" project-map)
        (+leader-key leader-map "g" "git" git-map)
        (evil-define-key '(normal visual) 'global (kbd "<leader>") leader-map))
    (define-key evil-ex-completion-map [escape] #'abort-recursive-edit)
    (define-key evil-ex-search-keymap [escape] #'abort-recursive-edit))

(use-package which-key
    :config
    (setq which-key-idle-delay 0.3)
    (which-key-mode 1))

(use-package magit
    :bind ("C-x g" . magit-status))

(use-package projectile
    :config
    (projectile-mode 1))
