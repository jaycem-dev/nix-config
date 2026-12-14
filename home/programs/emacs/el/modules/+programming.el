;;; +programming.el --- Projects, Git and language support -*- lexical-binding: t; -*-

(use-package magit
    :demand t
    :custom
    (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
    :bind ("C-x g" . magit-status))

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
