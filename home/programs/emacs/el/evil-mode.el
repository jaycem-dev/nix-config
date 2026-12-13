;;; evil-mode.el --- Evil and leader keybindings -*- lexical-binding: t; -*-

(defun +leader-key (map key desc command)
    "Bind KEY in MAP to COMMAND with DESC as its which-key label."
    (define-key map (kbd key) (cons desc command)))

(defun +leader-prefix (map name prefix-map)
    "Bind PREFIX-MAP under the first letter of NAME in MAP."
    (+leader-key map (substring name 0 1) name prefix-map))

(defun +switch-buffer ()
    "Switch buffers without suggesting the Messages log."
    (interactive)
    (let* ((current-name (buffer-name))
           (previous (other-buffer))
           (default (unless (equal (buffer-name previous) "*Messages*") previous)))
        (switch-to-buffer
         (read-buffer "Switch to buffer: " default
                      (confirm-nonexistent-file-or-buffer)
                      (lambda (candidate)
                          (let ((name (if (consp candidate) (car candidate) candidate)))
                              (not (member name (list current-name "*Messages*")))))))))

(defun +eval-elisp-buffer-or-region ()
    "Evaluate the active region or the current Emacs Lisp buffer."
    (interactive)
    (unless (derived-mode-p 'emacs-lisp-mode 'lisp-interaction-mode)
        (user-error "This command evaluates Emacs Lisp buffers"))
    (if (use-region-p)
        (eval-region (region-beginning) (region-end))
        (eval-buffer)))

(use-package evil
    :init
    (setq evil-want-C-u-scroll t
          evil-want-keybinding nil)
    :config
    (evil-mode 1)
    (evil-define-key 'normal 'global (kbd "gcc") #'comment-line)
    (evil-define-key 'visual 'global (kbd "gc") #'comment-or-uncomment-region)
    (evil-set-leader '(normal visual) (kbd "SPC"))
    (let ((leader-map (make-sparse-keymap))
          (buffer-map (make-sparse-keymap))
          (code-map (make-sparse-keymap))
          (file-map (make-sparse-keymap))
          (open-map (make-sparse-keymap))
          (project-map (make-sparse-keymap))
          (git-map (make-sparse-keymap)))
        ;; <leader> b --- buffer
        (+leader-key buffer-map "[" "Previous buffer" #'previous-buffer)
        (+leader-key buffer-map "]" "Next buffer" #'next-buffer)
        (+leader-key buffer-map "b" "Switch buffer" #'+switch-buffer)
        (+leader-key buffer-map "c" "Clone buffer" #'clone-indirect-buffer)
        (+leader-key buffer-map "C" "Clone buffer in other window" #'clone-indirect-buffer-other-window)
        (+leader-key buffer-map "d" "Kill buffer" #'kill-current-buffer)
        (+leader-key buffer-map "i" "List buffers" #'ibuffer)
        (+leader-key buffer-map "k" "Kill buffer" #'kill-current-buffer)
        (+leader-key buffer-map "l" "Switch to last buffer" #'evil-switch-to-windows-last-buffer)
        (+leader-key buffer-map "m" "Set bookmark" #'bookmark-set)
        (+leader-key buffer-map "M" "Delete bookmark" #'bookmark-delete)
        (+leader-key buffer-map "n" "Next buffer" #'next-buffer)
        (+leader-key buffer-map "N" "New empty buffer" #'evil-buffer-new)
        (+leader-key buffer-map "p" "Previous buffer" #'previous-buffer)
        (+leader-key buffer-map "r" "Revert buffer" #'revert-buffer)
        (+leader-key buffer-map "R" "Rename buffer" #'rename-buffer)
        (+leader-key buffer-map "s" "Save buffer" #'basic-save-buffer)
        (+leader-key buffer-map "S" "Save all buffers" #'evil-write-all)
        (+leader-key buffer-map "z" "Bury buffer" #'bury-buffer)

        ;; <leader> p --- project (Doom's projectile binds)
        (+leader-key project-map "!" "Run cmd in project root" #'projectile-run-shell-command-in-root)
        (+leader-key project-map "&" "Async cmd in project root" #'projectile-run-async-shell-command-in-root)
        (+leader-key project-map "a" "Add new project" #'projectile-add-known-project)
        (+leader-key project-map "b" "Switch to project buffer" #'projectile-switch-to-buffer)
        (+leader-key project-map "c" "Compile in project" #'projectile-compile-project)
        (+leader-key project-map "C" "Repeat last command" #'projectile-repeat-last-command)
        (+leader-key project-map "d" "Remove known project" #'projectile-remove-known-project)
        (+leader-key project-map "e" "Edit project .dir-locals" #'projectile-edit-dir-locals)
        (+leader-key project-map "f" "Find file in project" #'projectile-find-file)
        (+leader-key project-map "g" "Configure project" #'projectile-configure-project)
        (+leader-key project-map "i" "Invalidate project cache" #'projectile-invalidate-cache)
        (+leader-key project-map "k" "Kill project buffers" #'projectile-kill-buffers)
        (+leader-key project-map "o" "Find sibling file" #'find-sibling-file)
        (+leader-key project-map "p" "Switch project" #'projectile-switch-project)
        (+leader-key project-map "r" "Find recent project files" #'projectile-recentf)
        (+leader-key project-map "R" "Run project" #'projectile-run-project)
        (+leader-key project-map "s" "Save project files" #'projectile-save-project-buffers)
        (+leader-key project-map "T" "Test project" #'projectile-test-project)
        (+leader-key code-map "e" "Evaluate buffer or region" #'+eval-elisp-buffer-or-region)
        (+leader-key file-map "d" "Open file or directory" #'find-file)
        (+leader-key open-map "-" "Dired" #'dired-jump)
        (+leader-key git-map "g" "Magit status" #'magit-status)
        (+leader-prefix leader-map "buffers" buffer-map)
        (+leader-prefix leader-map "code" code-map)
        (+leader-prefix leader-map "file" file-map)
        (+leader-prefix leader-map "open" open-map)
        (+leader-prefix leader-map "project" project-map)
        (+leader-prefix leader-map "git" git-map)
        (dolist (map (list leader-map buffer-map code-map file-map open-map project-map git-map))
            (+leader-key map "<escape>" "ignore" #'ignore))
        (evil-define-key '(normal visual) 'global (kbd "<leader>") leader-map)))

(use-package evil-collection
    :after evil
    :custom
    (evil-collection-key-blacklist '("SPC"))
    :config
    (evil-collection-init))
