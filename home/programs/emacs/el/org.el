;;; org.el --- Org tasks, capture and clocking -*- lexical-binding: t; -*-

(defvar-local +org-auto-sort-checkboxes t)

(put '+org-auto-sort-checkboxes 'safe-local-variable #'booleanp)

(defun +org-sort-checkbox-list ()
    "Sort the current checklist when automatic sorting is enabled."
    (when (and +org-auto-sort-checkboxes
               (org-at-item-checkbox-p)
               (not (org-entry-get nil "ORDERED" 'inherit))
               (not (org-at-radio-list-p))
               (not (bound-and-true-p org-list-checkbox-radio-mode)))
        (save-excursion
            (org-sort-list nil ?x))))

(defun +org-sync-checkbox-state ()
    "Sync a TODO or DONE heading with its checkbox progress cookie."
    (save-excursion
        (unless (org-before-first-heading-p)
            (org-back-to-heading t)
            (let ((state (org-get-todo-state))
                  (title (org-get-heading t t t t)))
                (when (and (member state '("TODO" "DONE"))
                           (string-match "\\[\\([0-9]+\\)\\(?:/\\([1-9][0-9]*\\)\\|%\\)\\]" title))
                    (let* ((total (or (match-string 2 title) "100"))
                           (next (if (equal (match-string 1 title) total) "DONE" "TODO")))
                        (unless (equal state next)
                            (org-todo next))))))))

(defun +org-refile-completed (change)
    "Move newly done tasks under the current file's top-level Completed heading."
    (when (and buffer-file-name
               (eq (plist-get change :type) 'todo-state-change)
               (member (plist-get change :to) org-done-keywords)
               (org-entry-is-done-p))
        (org-with-wide-buffer
         (org-back-to-heading t)
         (unless (equal (car (org-get-outline-path t)) "Completed")
             (let ((mark-active nil)
                   (org-reverse-note-order nil)
                   (target
                    (save-excursion
                        (goto-char (point-min))
                        (unless (re-search-forward "^\\* Completed[ \t]*$" nil t)
                            (goto-char (point-max))
                            (unless (bolp) (insert "\n"))
                            (insert "* Completed\n")
                            (forward-line -1))
                        (line-beginning-position))))
                 (org-refile nil nil (list "Completed" buffer-file-name nil target)))))))

(defun +org-notes-directory ()
    "Return the directory for standalone notes."
    (expand-file-name "notes/" org-directory))

(defun +org-find-note ()
    "Open or create a file in the Org notes directory."
    (interactive)
    (let ((default-directory (+org-notes-directory)))
        (call-interactively #'find-file)))

(defun +org-browse-notes ()
    "Browse the Org notes directory in Dired."
    (interactive)
    (dired (+org-notes-directory)))

(defun +org-search-notes ()
    "Search files recursively in the Org notes directory."
    (interactive)
    (consult-ripgrep (+org-notes-directory)))

(defun +org-jump-to-heading ()
    "Jump to an Org heading up to level three in agenda files or notes."
    (interactive)
    (require 'org-refile)
    (let* ((files (delete-dups
                   (append (org-agenda-files)
                           (directory-files-recursively (+org-notes-directory) "\\.org\\'"))))
           (org-refile-targets (list (cons files '(:maxlevel . 3))))
           (org-refile-use-outline-path 'file)
           (org-outline-path-complete-in-steps nil)
           (org-refile-history nil)
           (org-refile-target-table nil))
        (unless files
            (user-error "No Org files found"))
        (pcase-let ((`(,_ ,file ,_ ,position)
                     (org-refile-get-location "Jump to Org heading")))
            (find-file file)
            (when position
                (widen)
                (goto-char position)
                (org-fold-show-context)))))

(defun +org-set-buffer-faces ()
    "Use proportional prose, fixed-width code, and larger top-level headings."
    (variable-pitch-mode 1)
    (dolist (face '(org-block org-block-begin-line org-block-end-line
                    org-code org-verbatim org-table))
        (face-remap-add-relative face :inherit 'fixed-pitch))
    (face-remap-add-relative 'org-level-1 :height 1.25)
    (face-remap-add-relative 'org-level-2 :height 1.10))

(use-package org
    :commands org-store-link
    :hook (org-mode . +org-set-buffer-faces)
    :init
    (setq org-directory "~/Documents/org/"
          org-default-notes-file (expand-file-name "inbox.org" org-directory)
          org-agenda-files (list org-directory))
    (make-directory (+org-notes-directory) t)
    (add-hook 'org-checkbox-statistics-hook #'+org-sort-checkbox-list)
    (add-hook 'org-checkbox-statistics-hook #'+org-sync-checkbox-state 90)
    (add-hook 'org-trigger-hook #'+org-refile-completed))

(use-package org-capture
    :commands (org-capture org-capture-goto-target)
    :init
    (setq org-capture-templates
          '(("n" "Inbox note" entry (file org-default-notes-file)
             "* %^{Title}\n%U\n%?")
            ("t" "Task" entry (file "todo.org")
             "* TODO %?")
            ("j" "Journal" entry (file+olp+datetree "journal.org")
             "* %U %?")
            ("p" "Project" entry (file "projects.org")
             "* %^{Project name}\n%?")
            ("e" "Event" entry (file "calendar.org")
             "* %^{Event}\n%^T\n%?")
            ("c" "Contact" entry (file "contacts.org")
             "* %^{Name}\n:PROPERTIES:\n:EMAIL: %^{Email}\n:PHONE: %^{Phone}\n:END:\n%?"))))

(use-package org-clock
    :commands (org-clock-cancel org-clock-goto))
