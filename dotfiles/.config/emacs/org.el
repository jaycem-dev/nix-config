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

(defun +org-find-note ()
  "Open or create a file in the Org directory."
  (interactive)
  (let ((default-directory org-directory))
    (call-interactively #'find-file)))

(defun +org-browse-notes ()
  "Browse the Org directory in Dired."
  (interactive)
  (dired org-directory))

(defun +org-capture-payment-plan ()
  "Build a capture template for a fixed number of monthly payments."
  (let ((count (read-number "Number of payments: ")))
    (unless (and (integerp count) (> count 0))
      (user-error "Enter a positive whole number of payments"))
    (let* ((first (decode-time (org-read-date nil t nil "First due date")))
           (first-day (decoded-time-day first))
           (month (decoded-time-month first))
           (year (decoded-time-year first))
           (payments
            (cl-loop for number from 1 to count
                     for due-month = (decode-time (encode-time 0 0 12 1 (+ month (1- number)) year))
                     for due-year = (decoded-time-year due-month)
                     for due-month-number = (decoded-time-month due-month)
                     for day = (min first-day (calendar-last-day-of-month due-month-number due-year))
                     for date = (encode-time 0 0 12 day due-month-number due-year)
                     collect (format "** TODO %%\\1 (%d/%d) - %%\\2\nDEADLINE: %s"
                                     number count (format-time-string "<%Y-%m-%d %a>" date)))))
      (concat "* %^{Title}\n:PROPERTIES:\n:AMOUNT_PER_PAYMENT: %^{Amount per payment}\n:END:\n%?\n\n"
              (string-join payments "\n\n")))))

(defun +org-set-buffer-faces ()
  "Use proportional prose, fixed-width code, and bold headings."
  (variable-pitch-mode 1)
  (dolist (face '(org-block org-block-begin-line org-block-end-line
			    org-code org-verbatim org-table))
    (face-remap-add-relative face :inherit 'fixed-pitch))
  (dolist (face org-level-faces)
    (face-remap-add-relative face :weight 'bold))
  (face-remap-add-relative 'org-level-1 :height 1.25)
  (face-remap-add-relative 'org-level-2 :height 1.10))

(use-package org
  :commands org-store-link
  :hook (org-mode . +org-set-buffer-faces)
  :config
  (setq org-M-RET-may-split-line '((default . nil)))
  (setq org-log-done 'time)
  (setq org-log-into-drawer t)
  (setq org-insert-heading-respect-content t)
  :init
  (setq org-directory "~/Documents/org/"
        org-default-notes-file (expand-file-name "tasks.org" org-directory)
        org-agenda-files
        (mapcar (lambda (file) (expand-file-name file org-directory))
                '("notes.org" "tasks.org" "calendar.org" "contacts.org")))
  (make-directory org-directory t)
  (add-hook 'org-checkbox-statistics-hook #'+org-sort-checkbox-list))

(use-package org-capture
  :commands (org-capture org-capture-goto-target)
  :init
  (setq org-capture-templates
        '(("t" "Task" entry (file "tasks.org")
           "* TODO %^{Title}
:PROPERTIES:
:CREATED: %U
:CAPTURED: %a
:END:
%?")
          ("n" "Note" entry (file "notes.org")
           "* %^{Title}
:PROPERTIES:
:CREATED: %U
:CAPTURED: %a
:END:
%?"
           :prepend t)
          ("e" "Event" entry (file+headline "calendar.org" "Events")
           "* %^{Event}
%^{Date and time}T
%?")
          ("b" "Payment plan" entry (file "calendar.org")
           (function +org-capture-payment-plan))
          ("d" "Task with deadline" entry (file "tasks.org")
           "* TODO %^{Title}
DEADLINE: %^{Due date}t
:PROPERTIES:
:CREATED: %U
:CAPTURED: %a
:END:
%?")
          ("c" "Contact" entry (file "contacts.org")
           "* %^{Name} %^{Groups}g
:PROPERTIES:
:EMAIL: %^{Email}
:PHONE: %^{Phone}
:CATEGORY: Birthday
%(if (y-or-n-p \"Add a birthday? \")
     (format \":BIRTHDAY: <%s +1y>\\n\" (org-read-date nil nil nil \"Birthday\"))
   \"\"):CREATED: %U
:END:
%?"))))

(use-package org-clock
  :commands (org-clock-cancel org-clock-goto))
