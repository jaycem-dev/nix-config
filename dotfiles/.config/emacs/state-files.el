;;; state-files.el --- Locations for generated Emacs files -*- lexical-binding: t; -*-

(require 'xdg)

(setq create-lockfiles nil
      make-backup-files nil)

(let* ((state-directory (expand-file-name "emacs/" (xdg-state-home)))
       (auto-save-directory (expand-file-name "auto-save/" state-directory))
       (transient-directory (expand-file-name "transient/" state-directory)))
  (make-directory auto-save-directory t)
  (setq auto-save-file-name-transforms `((".*" ,auto-save-directory t))
        auto-save-list-file-prefix (expand-file-name ".saves-" auto-save-directory)
        bookmark-default-file (expand-file-name "bookmarks.eld" state-directory)
        custom-file (expand-file-name "custom.el" state-directory)
        desktop-dirname state-directory
        desktop-path (list state-directory)
        elfeed-db-directory (expand-file-name "elfeed/" state-directory)
        forge-database-file (expand-file-name "forge-database.sqlite" state-directory)
        multisession-directory (expand-file-name "multisession/" state-directory)
        project-list-file (expand-file-name "projects.eld" state-directory)
        recentf-save-file (expand-file-name "recentf" state-directory)
        save-place-file (expand-file-name "places.eld" state-directory)
        savehist-file (expand-file-name "history" state-directory)
        shell-maker-root-path (expand-file-name "shell-maker/" state-directory)
        tramp-persistency-file-name (expand-file-name "tramp" state-directory)
        transient-history-file (expand-file-name "history.el" transient-directory)
        transient-levels-file (expand-file-name "levels.el" transient-directory)
        transient-values-file (expand-file-name "values.el" transient-directory)
        url-configuration-directory (expand-file-name "url/" state-directory)
        url-cache-directory (expand-file-name "emacs/url/" (xdg-cache-home)))
  (make-directory url-configuration-directory t))

(load custom-file 'noerror 'nomessage)

(setq agent-shell-dot-subdir-function
      (lambda (subdir)
        (let ((project-id (secure-hash 'sha256 (agent-shell-cwd))))
          (expand-file-name (concat "emacs/agent-shell/" project-id "/" subdir)
                            (xdg-state-home)))))
