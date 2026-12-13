;;; plugins.el --- Emacs package configuration -*- lexical-binding: t; -*-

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

(use-package project
    :custom
    (project-list-file (expand-file-name "emacs/projects.eld" (xdg-state-home)))
    (project-switch-commands #'project-find-file)
    (project-vc-extra-root-markers '(".projectile")))

(use-package agent-shell
    :commands agent-shell
    :custom
    (agent-shell-context-sources nil)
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

(use-package doom-modeline
    :custom
    (nerd-icons-font-family "Symbols Nerd Font Mono")
    :config
    (doom-modeline-mode 1))

(use-package diredfl
    :hook (dired-mode . diredfl-mode))

(use-package nerd-icons-dired
    :hook (dired-mode . nerd-icons-dired-mode))
