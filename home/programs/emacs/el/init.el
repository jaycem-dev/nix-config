;;; init.el --- Emacs config -*- lexical-binding: t; -*-

(setq inhibit-startup-echo-area-message "jay")

(dolist (file '("opts.el" "evil-mode.el" "plugins.el"))
    (load (expand-file-name file user-emacs-directory) nil 'nomessage))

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
