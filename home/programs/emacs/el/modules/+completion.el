;;; +completion.el --- Fido and Corfu -*- lexical-binding: t; -*-

;; Let Fido show candidates without eagerly opening a second completions window.
(setopt completion-eager-display nil)
(fido-vertical-mode 1)

(keymap-set icomplete-fido-mode-map "SPC" #'self-insert-command)

;; Fido resets completion styles on entry. Use Orderless for multi-term searches.
(use-package orderless
    :demand t
    :hook (icomplete-minibuffer-setup . +fido-completion-styles)
    :preface
    (defun +fido-completion-styles ()
        (setq-local completion-flex-nospace t
                    completion-styles '(flex orderless)
                    completion-category-defaults nil)))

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

;; Workarounds
;; TODO: Find a single Escape binding that covers the minibuffer and Fido.
(dolist (map (list minibuffer-local-map
                   minibuffer-local-ns-map
                   minibuffer-local-completion-map
                   minibuffer-local-must-match-map
                   minibuffer-local-isearch-map
                   read-expression-map
                   icomplete-fido-mode-map))
    (define-key map [escape] #'abort-recursive-edit))
