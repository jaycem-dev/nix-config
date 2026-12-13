;;; opts.el --- General Emacs options -*- lexical-binding: t; -*-

;; remove window decorations
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(setq display-line-numbers-type 'relative
      display-line-numbers-current-absolute t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

(add-hook 'dired-mode-hook #'hl-line-mode)

;; Let Fido show candidates without eagerly opening a second completions window.
(setopt completion-eager-display nil)
(fido-vertical-mode 1)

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
          desktop-dirname state-directory
          desktop-path (list state-directory)
          transient-history-file (expand-file-name "history.el" transient-directory)
          transient-levels-file (expand-file-name "levels.el" transient-directory)
          transient-values-file (expand-file-name "values.el" transient-directory)))

;; open a scratch buffer after startup instead of the splash screen
(setq initial-buffer-choice t)
