;;; agents.el --- Agent Shell setup and notifications -*- lexical-binding: t; -*-

(use-package agent-shell
  :ensure t
  :commands (agent-shell agent-shell-new-shell agent-shell-switch-buffer
             agent-shell-set-session-model agent-shell-fork)
  :hook ((agent-shell-mode . (lambda ()
                                (setq-local hl-line-range-function
                                            (lambda ()
                                                (unless (comint-after-pmark-p)
                                                    (cons (line-beginning-position)
                                                          (line-beginning-position 2)))))))
         (agent-shell-viewport-edit-mode . (lambda ()
                                              (setq-local global-hl-line-mode nil))))
  :custom
  (agent-shell-context-sources nil)
  (agent-shell-session-restore-verbosity 'full)
  (agent-shell-session-choices-function
   (lambda (choices)
     ;; The generic shell switcher can jump to an unrelated project.
     (if (project-current)
         (seq-remove (lambda (choice) (eq (cdr choice) :other-shell)) choices)
       choices)))
  :config
  ;; TODO: Add configurations for more agents.
  (require 'agent-shell-opencode)
  (setopt agent-shell-preferred-agent-config
          (agent-shell-opencode-make-agent-config)))

(use-package agent-shell-attention
  :ensure t
  :commands (agent-shell-attention-open-menu agent-shell-attention-dashboard)
  :after agent-shell
  :demand t
  :custom
  (agent-shell-attention-notify-function #'agent-shell-attention-notify-default)
  :config
  (agent-shell-attention-mode 1))
