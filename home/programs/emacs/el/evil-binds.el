;;; evil-binds.el --- Evil setup, leader maps and keybindings -*- lexical-binding: t; -*-

(use-package evil
  :init
  (setq evil-want-C-u-scroll t
        evil-want-keybinding nil)
  :custom
  (evil-undo-system 'undo-redo)
  :config
  (evil-mode -1))

(defun +evil-collection-init-on-enable ()
  "Initialize Evil Collection the first time Evil mode is enabled."
  (when evil-mode
    (evil-collection-init)
    ;; Apply local Dired bindings after Evil Collection's defaults.
    (with-eval-after-load 'dired
      (evil-define-key 'normal dired-mode-map
        (kbd "RET") #'dired-find-alternate-file
        (kbd "<return>") #'dired-find-alternate-file
        (kbd "C-RET") #'dired-do-open
        (kbd "<C-return>") #'dired-do-open
        (kbd "<left>") #'dired-up-directory
        (kbd "<right>") #'dired-find-alternate-file
        (kbd "a") #'dired-create-empty-file
        (kbd "A") #'dired-create-directory
        (kbd "y") #'dired-do-copy
        (kbd "r") #'dired-do-rename
        (kbd "d") #'dired-do-delete
        (kbd "TAB") #'dired-hide-details-mode))
    (remove-hook 'evil-mode-hook #'+evil-collection-init-on-enable)))

(use-package evil-collection
  :commands evil-collection-init
  :custom
  (evil-collection-evil-ghostel-escape 'auto)
  :init
  (add-hook 'evil-mode-hook #'+evil-collection-init-on-enable))

(use-package evil-ghostel
  :after (evil ghostel)
  :hook (ghostel-mode . evil-ghostel-mode))

(global-set-key (kbd "<escape>") #'keyboard-escape-quit)

;; I try to mirror builtin emacs binds, when possible I'll use the direct map
;; uppercase letter for equivalent of c-letter on normal emacs prefix
(with-eval-after-load 'evil
  (with-eval-after-load 'org
    ;; Keep Org's list-aware insertion instead of the inherited Outline binding.
    (evil-define-key 'normal org-mode-map (kbd "M-<return>") #'org-meta-return))
  (evil-define-key 'normal 'global (kbd "gcc") #'comment-line)
  (evil-define-key 'visual 'global (kbd "gc") #'comment-or-uncomment-region)
  (evil-set-leader '(normal visual) (kbd "SPC"))
  (evil-define-key '(normal visual) 'global
    (kbd "<leader> :") #'execute-extended-command
    (kbd "<leader> x") #'scratch-buffer
    (kbd "<leader> u") #'universal-argument
    (kbd "<leader> /") #'project-find-regexp
    (kbd "<leader> SPC") #'project-find-file
    (kbd "<leader> h") #'help-command
    (kbd "<leader> w") #'evil-window-map
    (kbd "<leader> b") #'switch-to-buffer
    (kbd "<leader> f") #'find-file
    (kbd "<leader> g") #'magit-status
    (kbd "<leader> B") #'list-buffers
    (kbd "<leader> a") +agent-shell-map
    (kbd "<leader> c") +code-map
    (kbd "<leader> n") +notes-map
    (kbd "<leader> t") +toggle-map
    (kbd "<leader> p") project-prefix-map
    (kbd "<leader> s") (define-keymap :parent +search-map
                         "j" #'evil-show-jumps
                         "r" #'evil-show-marks)))
