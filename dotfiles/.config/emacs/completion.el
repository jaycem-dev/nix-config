;;; completion.el --- mini buffer, at-point and navigation -*- lexical-binding: t; -*-

;;; opts
;; TODO: See alternative. This could interfere with other completions
(setopt completion-eager-display nil ; don't open suggestion windows automatically when on minibuffer.
	icomplete-vertical-render-prefix-indicator t)
(fido-vertical-mode 1)
(keymap-set icomplete-fido-mode-map "SPC" #'self-insert-command) ; insert spc instead of completion

(use-package orderless
  :ensure t
  ;; Load Orderless to register its style even though :hook implies deferral.
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t)
  :hook (icomplete-minibuffer-setup . +fido-completion-styles)
  :preface
  (defun +fido-completion-styles ()
    ;; Restore the configured styles after Fido's minibuffer setup.
    (when fido-mode
      (setq-local completion-styles (default-value 'completion-styles)
                  completion-category-defaults (default-value 'completion-category-defaults)))))

;;; corfu - point completion
(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)
  (corfu-preselect 'prompt)
  (global-corfu-minibuffer nil)
  :config
  (global-corfu-mode 1))

(use-package corfu-popupinfo
  :after corfu
  :custom
  (corfu-popupinfo-delay '(0.3 . 0.5))
  :config
  (keymap-set corfu-popupinfo-map "C-h" #'corfu-popupinfo-toggle)
  (corfu-popupinfo-mode 1))
