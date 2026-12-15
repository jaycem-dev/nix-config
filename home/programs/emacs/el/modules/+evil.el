;;; +evil.el --- Evil and Evil Collection -*- lexical-binding: t; -*-

(use-package evil
    :init
    (setq evil-want-C-u-scroll t
          evil-want-keybinding nil)
    :config
    (evil-mode 1))

(use-package evil-collection
    :after evil
    :custom
    (evil-collection-key-blacklist '("SPC"))
    :config
    (evil-collection-init))

(defun +leader-map (&optional parent)
    "Make a leader map where Escape cancels the prefix."
    (define-keymap :parent parent "<escape>" #'ignore))

(defun +leader-key (map key desc command)
    "Bind KEY in MAP to COMMAND with DESC as its which-key label."
    (when (keymapp command)
        (setq command (+leader-map command)))
    (define-key map (kbd key) (cons desc command)))

(defun +leader-prefix (map name prefix-map)
    "Bind PREFIX-MAP under the first letter of NAME in MAP."
    (+leader-key map (substring name 0 1) name prefix-map))
