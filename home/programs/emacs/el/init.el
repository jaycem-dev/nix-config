;;; init.el --- Emacs config -*- lexical-binding: t; -*-

(dolist (module '("defaults" "ui" "evil" "ghostel" "bindings" "completion"
                  "programming" "org" "agent-shell" "dired"))
  (load (expand-file-name (format "modules/+%s.el" module) user-emacs-directory)
        nil 'nomessage))
