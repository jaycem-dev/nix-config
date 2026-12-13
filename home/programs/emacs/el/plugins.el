;;; plugins.el --- Emacs package configuration -*- lexical-binding: t; -*-

(use-package which-key
    :config
    (setq which-key-idle-delay 0.3
          which-key-separator " → "
          which-key-add-column-padding 5)
    (add-to-list 'which-key-replacement-alist '((nil . "\\`ignore\\'") . t))
    (which-key-mode 1))

(use-package magit
    :demand t
    :custom
    (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
    :bind ("C-x g" . magit-status))

(use-package project
    :custom
    (project-list-file (expand-file-name "emacs/projects.eld" (xdg-state-home)))
    (project-switch-commands #'project-find-file)
    (project-ignore-buffer-conditions
     '("\\`[ *]" "\\`acp-client-stderr(" (derived-mode . special-mode)))
    (project-vc-extra-root-markers '(".projectile")))

(use-package recentf
    :custom
    (recentf-save-file (expand-file-name "emacs/recentf" (xdg-state-home)))
    :config
    (recentf-mode 1))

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

(use-package eglot
    :commands (eglot-code-actions eglot-format eglot-find-implementation
               eglot-code-action-organize-imports eglot-rename eglot-find-typeDefinition)
    ;; These servers are installed by home/programs/dev.nix.
    :hook ((nix-ts-mode lua-mode lua-ts-mode bash-ts-mode
            html-mode html-ts-mode mhtml-mode mhtml-ts-mode
            css-mode css-ts-mode js-json-mode json-ts-mode) . eglot-ensure)
    :config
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

(defvar-local +org-auto-sort-checkboxes t)

(put '+org-auto-sort-checkboxes 'safe-local-variable #'booleanp)

(defun +org-sort-checkbox-list ()
    "Sort the current checklist when automatic sorting is enabled."
    (when (and +org-auto-sort-checkboxes
               (org-at-item-checkbox-p)
               (not (org-entry-get nil "ORDERED" 'inherit))
               (not (org-at-radio-list-p))
               (not (bound-and-true-p org-list-checkbox-radio-mode)))
        (save-excursion
            (org-sort-list nil ?x))))

(defun +org-sync-checkbox-state ()
    "Sync a TODO or DONE heading with its checkbox progress cookie."
    (save-excursion
        (unless (org-before-first-heading-p)
            (org-back-to-heading t)
            (let ((state (org-get-todo-state))
                  (title (org-get-heading t t t t)))
                (when (and (member state '("TODO" "DONE"))
                           (string-match "\\[\\([0-9]+\\)\\(?:/\\([1-9][0-9]*\\)\\|%\\)\\]" title))
                    (let* ((total (or (match-string 2 title) "100"))
                           (next (if (equal (match-string 1 title) total) "DONE" "TODO")))
                        (unless (equal state next)
                            (org-todo next))))))))

(defun +org-refile-completed (change)
    "Move newly done tasks under the current file's top-level Completed heading."
    (when (and buffer-file-name
               (eq (plist-get change :type) 'todo-state-change)
               (member (plist-get change :to) org-done-keywords)
               (org-entry-is-done-p))
        (org-with-wide-buffer
         (org-back-to-heading t)
         (unless (equal (car (org-get-outline-path t)) "Completed")
             (let ((mark-active nil)
                   (org-reverse-note-order nil)
                   (target
                    (save-excursion
                        (goto-char (point-min))
                        (unless (re-search-forward "^\\* Completed[ \t]*$" nil t)
                            (goto-char (point-max))
                            (unless (bolp) (insert "\n"))
                            (insert "* Completed\n")
                            (forward-line -1))
                        (line-beginning-position))))
                 (org-refile nil nil (list "Completed" buffer-file-name nil target)))))))

(use-package org
    :commands org-store-link
    :init
    (add-hook 'org-checkbox-statistics-hook #'+org-sort-checkbox-list)
    (add-hook 'org-checkbox-statistics-hook #'+org-sync-checkbox-state 90)
    (add-hook 'org-trigger-hook #'+org-refile-completed))

(use-package org-capture
    :commands (org-capture org-capture-goto-target))

(use-package org-clock
    :commands (org-clock-cancel org-clock-goto))

(use-package shell-maker
    :defer t
    :custom
    (shell-maker-root-path (expand-file-name "emacs/shell-maker/" (xdg-state-home))))

(use-package agent-shell
    :commands (agent-shell agent-shell-new-shell agent-shell-switch-buffer)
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

(use-package doom-modeline
    :custom
    (nerd-icons-font-family "Symbols Nerd Font Mono")
    :config
    (doom-modeline-mode 1))

(use-package dired
    :hook ((dired-mode . dired-hide-details-mode)
           (dired-mode . (lambda () (setq-local delete-by-moving-to-trash t))))
    :custom
    (dired-listing-switches "-Al --group-directories-first")
    (dired-create-empty-file-in-current-directory t)
    (dired-mark-region 'line)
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

(use-package diredfl
    :hook (dired-mode . diredfl-mode))

(use-package nerd-icons-dired
    :hook (dired-mode . nerd-icons-dired-mode))
