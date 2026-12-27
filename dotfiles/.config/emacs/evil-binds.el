;;; evil-binds.el --- Evil setup, leader maps and keybindings -*- lexical-binding: t; -*-

(defun +copy-file-path (&optional relative)
  "Copy the current file's path.  If RELATIVE, use the project root."
  (interactive)
  (let ((path (buffer-file-name (buffer-base-buffer))))
    (unless path
      (user-error "Current buffer is not visiting a file"))
    (when relative
      (let ((project (project-current nil (file-name-directory path))))
        (unless project
          (user-error "Current file is not in a project"))
        (setq path (file-relative-name path (project-root project)))))
    (kill-new path)
    (message "Copied path: %s" path)))

(defun +copy-project-relative-file-path ()
  "Copy the current file's path relative to the project root."
  (interactive)
  (+copy-file-path t))

;; A fresh :ensure install can load evil-maps before :init.
(setq evil-want-C-u-scroll t)

(use-package evil
  :ensure t
  :pin melpa ; The snapshot fixes Normal mode on Emacs 31.
  :init
  (setq evil-want-keybinding nil)
  :custom
  (evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :ensure t
  :after evil
  :custom
  (evil-collection-key-blacklist '("SPC"))
  (evil-collection-evil-ghostel-escape 'auto)
  :config
  (evil-collection-init))

(use-package evil-ghostel
  :ensure t
  :after (evil ghostel)
  :hook (ghostel-mode . evil-ghostel-mode))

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

(global-set-key (kbd "<escape>") #'keyboard-escape-quit)

(use-package which-key
  :config
  (setq which-key-idle-delay 0.5
        which-key-separator " → "
        which-key-add-column-padding 5)
  (which-key-mode 1))

(with-eval-after-load 'evil
  (with-eval-after-load 'org
    ;; Keep Org's list-aware insertion instead of the inherited Outline binding.
    (evil-define-key 'normal org-mode-map (kbd "M-<return>") #'org-meta-return))
  (evil-define-key 'normal 'global (kbd "gcc") #'comment-line)
  (evil-define-key 'visual 'global (kbd "gc") #'comment-or-uncomment-region)
  (evil-set-leader '(normal visual) (kbd "SPC"))
  (let ((leader-map (+leader-map))
        (tab-map (make-sparse-keymap))
        (agent-map (make-sparse-keymap))
        (buffer-map (make-sparse-keymap))
        (code-map (make-sparse-keymap))
        (file-map (make-sparse-keymap))
        (git-map (make-sparse-keymap))
        (git-find-map (make-sparse-keymap))
        (git-list-map (make-sparse-keymap))
        (git-create-map (make-sparse-keymap))
        (insert-map (make-sparse-keymap))
        (notes-map (make-sparse-keymap))
        (open-map (make-sparse-keymap))
        (project-map (make-sparse-keymap))
        (quit-map (make-sparse-keymap))
        (search-map (make-sparse-keymap))
        (toggle-map (make-sparse-keymap)))
    (+leader-key leader-map ";" "Evaluate expression" #'pp-eval-expression)
    (+leader-key leader-map ":" "Run command" #'execute-extended-command)
    (+leader-key leader-map "x" "Switch to scratch buffer" #'scratch-buffer)
    (+leader-key leader-map "u" "Universal argument" #'universal-argument)
    (+leader-key leader-map "*" "Search project for symbol" #'project-find-regexp)
    (+leader-key leader-map "/" "Search project" #'project-find-regexp)
    (+leader-key leader-map "SPC" "Find file in project" #'project-find-file)
    (+leader-key leader-map "h" "help" help-map)
    (+leader-key leader-map "w" "windows" evil-window-map)

    ;; <leader> TAB --- tabs (built-in alternative to workspaces)
    (+leader-key tab-map "TAB" "Switch tab by name" #'tab-bar-switch-to-tab)
    (+leader-key tab-map "l" "Switch to last tab" #'tab-bar-switch-to-recent-tab)
    (+leader-key tab-map "n" "New tab" #'tab-bar-new-tab)
    (+leader-key tab-map "k" "Kill tab" #'tab-bar-close-tab)
    (+leader-key tab-map "r" "Rename tab" #'tab-bar-rename-tab)
    (+leader-key tab-map "0" "Switch to final tab" #'tab-bar-switch-to-last-tab)
    (dolist (key '("1" "2" "3" "4" "5" "6" "7" "8" "9"))
      (+leader-key tab-map key (concat "Select tab " key) #'tab-bar-select-tab))

    ;; <leader> a --- agent-shell
    (+leader-key agent-map "a" "Open agent shell" #'agent-shell)
    (+leader-key agent-map "n" "New shell" #'agent-shell-new-shell)
    (+leader-key agent-map "b" "Switch agent buffer" #'agent-shell-switch-buffer)
    (+leader-key agent-map "m" "Switch session model" #'agent-shell-set-session-model)
    (+leader-key agent-map "f" "Fork session" #'agent-shell-fork)
    (+leader-key agent-map "o" "Open attention menu" #'agent-shell-attention-open-menu)
    (+leader-key agent-map "d" "Open attention dashboard" #'agent-shell-attention-dashboard)

    ;; <leader> b --- buffer
    (+leader-key buffer-map "b" "Switch project buffer" #'project-switch-to-buffer)
    (+leader-key buffer-map "B" "Switch buffer (all)" #'switch-to-buffer)
    (+leader-key buffer-map "c" "Clone buffer" #'clone-indirect-buffer)
    (+leader-key buffer-map "C" "Clone buffer in other window" #'clone-indirect-buffer-other-window)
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
    (+leader-key buffer-map "z" "Bury buffer" #'bury-buffer)

    ;; <leader> c --- code
    (+leader-key code-map "a" "Eglot code actions" #'eglot-code-actions)
    (+leader-key code-map "c" "Compile" #'compile)
    (+leader-key code-map "C" "Recompile" #'recompile)
    (+leader-key code-map "d" "Find definitions" #'xref-find-definitions)
    (+leader-key code-map "D" "Find references" #'xref-find-references)
    (+leader-key code-map "e" "Evaluate buffer or region" #'elisp-eval-region-or-buffer)
    (+leader-key code-map "f" "Format buffer" #'apheleia-format-buffer)
    (+leader-key code-map "F" "Format buffer or region (LSP)" #'eglot-format)
    (+leader-key code-map "i" "Find implementations (Eglot)" #'eglot-find-implementation)
    (+leader-key code-map "k" "Show ElDoc documentation" #'eldoc-doc-buffer)
    (+leader-key code-map "o" "Organize imports (Eglot)" #'eglot-code-action-organize-imports)
    (+leader-key code-map "r" "Rename symbol (Eglot)" #'eglot-rename)
    (+leader-key code-map "t" "Find type definition (Eglot)" #'eglot-find-typeDefinition)
    (+leader-key code-map "w" "Delete trailing whitespace" #'delete-trailing-whitespace)
    (+leader-key code-map "x" "List buffer diagnostics" #'flymake-show-buffer-diagnostics)

    ;; <leader> f --- files
    (+leader-key file-map "c" "Open project .editorconfig" #'editorconfig-find-current-editorconfig)
    (+leader-key file-map "d" "Open directory in Dired" #'dired)
    (+leader-key file-map "f" "Find file" #'find-file)
    (+leader-key file-map "F" "Find files by name below directory" #'find-name-dired)
    (+leader-key file-map "r" "Open recent file" #'recentf-open-files)
    (+leader-key file-map "R" "Rename or move current file" #'rename-visited-file)
    (+leader-key file-map "s" "Save file" #'basic-save-buffer)
    (+leader-key file-map "S" "Save file as" #'write-file)
    (+leader-key file-map "y" "Copy project-relative file path" #'+copy-project-relative-file-path)
    (+leader-key file-map "Y" "Copy absolute file path" #'+copy-file-path)

    ;; <leader> g --- git
    (+leader-key git-map "/" "Magit dispatch" #'magit-dispatch)
    (+leader-key git-map "." "Magit file dispatch" #'magit-file-dispatch)
    (+leader-key git-map "b" "Check out branch" #'magit-branch-checkout)
    (+leader-key git-map "B" "Blame file" #'magit-blame-addition)
    (+leader-key git-map "C" "Clone repository" #'magit-clone)
    (+leader-key git-map "D" "Delete tracked file" #'magit-file-delete)
    (+leader-key git-map "F" "Fetch" #'magit-fetch)
    (+leader-key git-map "g" "Magit status" #'magit-status)
    (+leader-key git-map "G" "Magit status here" #'magit-status-here)
    (+leader-key git-map "L" "Show current file log" #'magit-log-buffer-file)
    (+leader-key git-map "R" "Revert file" #'vc-revert)
    (+leader-key git-map "S" "Stage current file" #'magit-file-stage)
    (+leader-key git-map "U" "Unstage current file" #'magit-file-unstage)
    (+leader-key git-find-map "f" "Find file at a revision" #'magit-find-file)
    (+leader-key git-find-map "g" "Find Git config file" #'magit-find-git-config-file)
    (+leader-key git-find-map "c" "Show commit" #'magit-show-commit)
    (+leader-key git-list-map "r" "List repositories" #'magit-list-repositories)
    (+leader-key git-list-map "s" "List submodules" #'magit-list-submodules)
    (+leader-key git-create-map "r" "Initialize repository" #'magit-init)
    (+leader-key git-create-map "c" "Create commit" #'magit-commit-create)
    (+leader-key git-create-map "f" "Create fixup commit" #'magit-commit-fixup)
    (+leader-key git-create-map "b" "Create and check out branch" #'magit-branch-and-checkout)
    (+leader-key git-map "f" "find" git-find-map)
    (+leader-key git-map "l" "list" git-list-map)
    (+leader-key git-map "c" "create" git-create-map)

    ;; <leader> i --- insert
    (+leader-key insert-map "e" "Insert emoji" #'emoji-search)
    (+leader-key insert-map "r" "Show Evil registers" #'evil-show-registers)
    (+leader-key insert-map "u" "Insert Unicode character" #'insert-char)
    (+leader-key insert-map "y" "Insert from kill ring" #'yank-from-kill-ring)

    ;; <leader> n --- notes
    (+leader-key notes-map "a" "Org agenda" #'org-agenda)
    (+leader-key notes-map "C" "Cancel Org clock" #'org-clock-cancel)
    (+leader-key notes-map "f" "Find or create Org file" #'+org-find-note)
    (+leader-key notes-map "d" "Open Dired on Org files" #'+org-browse-notes)
    (+leader-key notes-map "l" "Store Org link" #'org-store-link)
    (+leader-key notes-map "m" "Search Org tags" #'org-tags-view)
    (+leader-key notes-map "n" "Org capture" #'org-capture)
    (+leader-key notes-map "N" "Go to capture target" #'org-capture-goto-target)
    (+leader-key notes-map "o" "Go to active Org clock" #'org-clock-goto)
    (+leader-key notes-map "t" "List Org TODOs" #'org-todo-list)
    (+leader-key notes-map "v" "Search Org agenda" #'org-search-view)

    ;; <leader> o --- open
    (+leader-key open-map "-" "Dired" #'dired-jump)
    (+leader-key open-map "b" "Open file in browser" #'browse-url-of-file)
    (+leader-key open-map "f" "Make frame" #'make-frame)
    (+leader-key open-map "F" "Select frame by name" #'select-frame-by-name)
    (+leader-key open-map "E" "Open Eshell" #'eshell)
    (+leader-key open-map "t" "Open terminal at home" #'+open-ghostel)

    ;; <leader> p --- project
    (+leader-key project-map "." "Browse project root" #'project-dired)
    (+leader-key project-map "!" "Run cmd in project root" #'project-shell-command)
    (+leader-key project-map "&" "Async cmd in project root" #'project-async-shell-command)
    (+leader-key project-map "a" "Remember project" #'project-remember-project)
    (+leader-key project-map "b" "Switch to project buffer" #'project-switch-to-buffer)
    (+leader-key project-map "c" "Compile in project" #'project-compile)
    (+leader-key project-map "C" "Recompile project" #'project-recompile)
    (+leader-key project-map "d" "Forget project" #'project-forget-project)
    (+leader-key project-map "D" "Discover projects in directory" #'project-remember-projects-under)
    (+leader-key project-map "e" "Customize project .dir-locals" #'project-customize-dirlocals)
    (+leader-key project-map "f" "Find file in project" #'project-find-file)
    (+leader-key project-map "k" "Kill project buffers" #'project-kill-buffers)
    (+leader-key project-map "o" "Find sibling file" #'find-sibling-file)
    (+leader-key project-map "p" "Switch project" #'project-switch-project)
    (+leader-key project-map "s" "Save project files" #'project-save-some-buffers)

    ;; <leader> s --- search
    (+leader-key search-map "B" "Search selected buffers" #'multi-isearch-buffers)
    (+leader-key search-map "D" "Search directory recursively" #'rgrep)
    (+leader-key search-map "i" "Jump to symbol" #'imenu)
    (+leader-key search-map "L" "Jump to link" #'ffap-menu)
    (+leader-key search-map "j" "Show jump list" #'evil-show-jumps)
    (+leader-key search-map "m" "Jump to bookmark" #'bookmark-jump)
    (+leader-key search-map "p" "Search project" #'project-find-regexp)
    (+leader-key search-map "r" "Show marks" #'evil-show-marks)
    (+leader-key search-map "S" "Search for symbol at point" #'isearch-forward-symbol-at-point)
    (+leader-key search-map "t" "Look up dictionary definition" #'dictionary-search)

    ;; <leader> t --- toggles
    (+leader-key toggle-map "t" "Toggle terminal" #'+toggle-ghostel)
    (+leader-key toggle-map "TAB" "Toggle tab bar" #'tab-bar-mode)
    (+leader-key toggle-map "c" "Toggle fill-column indicator" #'global-display-fill-column-indicator-mode)
    (+leader-key toggle-map "f" "Toggle Flymake" #'flymake-mode)
    (+leader-key toggle-map "F" "Toggle fullscreen" #'toggle-frame-fullscreen)
    (+leader-key toggle-map "l" "Toggle line numbers" #'display-line-numbers-mode)
    (+leader-key toggle-map "r" "Toggle read-only mode" #'read-only-mode)
    (+leader-key toggle-map "v" "Toggle visible mode" #'visible-mode)
    (+leader-key toggle-map "w" "Toggle soft wrapping" #'visual-line-mode)

    (+leader-key leader-map "TAB" "tabs" tab-map)
    (+leader-prefix leader-map "agent-shell" agent-map)
    (+leader-prefix leader-map "buffers" buffer-map)
    (+leader-prefix leader-map "code" code-map)
    (+leader-prefix leader-map "file" file-map)
    (+leader-prefix leader-map "git" git-map)
    (+leader-prefix leader-map "insert" insert-map)
    (+leader-prefix leader-map "notes" notes-map)
    (+leader-prefix leader-map "open" open-map)
    (+leader-prefix leader-map "project" project-map)
    (+leader-prefix leader-map "quit/session" quit-map)
    (+leader-prefix leader-map "search" search-map)
    (+leader-prefix leader-map "toggle" toggle-map)
    (evil-define-key '(normal visual) 'global (kbd "<leader>") leader-map)))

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
