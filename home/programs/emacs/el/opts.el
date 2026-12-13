;;; opts.el --- General Emacs options -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq use-dialog-box nil)

(global-auto-revert-mode 1)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

(add-hook 'dired-mode-hook #'hl-line-mode)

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

;; Let Fido show candidates without eagerly opening a second completions window.
(setopt completion-eager-display nil)
(fido-vertical-mode 1)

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

(defun +read-buffer-to-switch (prompt)
    "Read a buffer name with PROMPT, without suggesting special or internal buffers."
    (let ((current (current-buffer))
          (previous (other-buffer)))
        (cl-labels ((visible-p (candidate)
                        (let* ((name (if (consp candidate) (car candidate) candidate))
                               (buffer (get-buffer name)))
                            (and buffer
                                 (not (eq buffer current))
                                 (not (string-match-p "\\`[ *]" name))
                                 (not (with-current-buffer buffer
                                          (derived-mode-p 'special-mode)))))))
            (read-buffer prompt
                         (when (visible-p (buffer-name previous)) previous)
                         (confirm-nonexistent-file-or-buffer)
                         #'visible-p))))

;; Share the filter across switchers without changing other buffer prompts.
(advice-add 'read-buffer-to-switch :override #'+read-buffer-to-switch)

;; Remove special buffers from list
(add-to-list 'display-buffer-alist
             '("\\`\\*shell\\*\\'" (display-buffer-in-side-window)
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
          custom-file (expand-file-name "custom.el" state-directory)
          desktop-dirname state-directory
          desktop-path (list state-directory)
          save-place-file (expand-file-name "places.eld" state-directory)
          transient-history-file (expand-file-name "history.el" transient-directory)
          transient-levels-file (expand-file-name "levels.el" transient-directory)
          transient-values-file (expand-file-name "values.el" transient-directory)))

(load custom-file 'noerror 'nomessage)
(save-place-mode 1)

;; open a scratch buffer after startup instead of the splash screen
(setq initial-buffer-choice t)
