;;; +org.el --- Org tasks, capture and clocking -*- lexical-binding: t; -*-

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

(use-package org
    :commands org-store-link
    :init
    (add-hook 'org-checkbox-statistics-hook #'+org-sort-checkbox-list)
    (add-hook 'org-checkbox-statistics-hook #'+org-sync-checkbox-state 90)
    (add-hook 'org-trigger-hook #'+org-refile-completed))

(use-package org-capture
    :commands (org-capture org-capture-goto-target))

(use-package org-clock
    :commands (org-clock-cancel org-clock-goto))
