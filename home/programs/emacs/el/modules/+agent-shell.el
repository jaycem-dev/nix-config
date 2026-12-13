;;; +agent-shell.el --- Agent Shell and OpenCode -*- lexical-binding: t; -*-

(use-package shell-maker
    :defer t
    :custom
    (shell-maker-root-path (expand-file-name "emacs/shell-maker/" (xdg-state-home))))

(use-package agent-shell
    :commands (agent-shell agent-shell-new-shell agent-shell-switch-buffer)
    :custom
    (agent-shell-context-sources nil)
    (agent-shell-session-restore-verbosity 'full)
    (agent-shell-dot-subdir-function
     (lambda (subdir)
         (let ((project-id (secure-hash 'sha256 (agent-shell-cwd))))
             (expand-file-name (concat "emacs/agent-shell/" project-id "/" subdir)
                               (xdg-state-home)))))
    (agent-shell-session-choices-function
     (lambda (choices)
         ;; The generic shell switcher can jump to an unrelated project.
         (if (project-current)
             (seq-remove (lambda (choice) (eq (cdr choice) :other-shell)) choices)
           choices)))
    :config
    (require 'agent-shell-opencode)
    (setopt agent-shell-preferred-agent-config
            (agent-shell-opencode-make-agent-config)))
