;;; +ghostel.el --- Ghostel terminal -*- lexical-binding: t; -*-

(use-package ghostel
    :commands (ghostel ghostel-buffer-list))

(use-package ghostel-project
    :commands (ghostel-project ghostel-project-buffer-list))

(use-package evil-ghostel
    :after (evil ghostel)
    :hook (ghostel-mode . evil-ghostel-mode))

(defun +ghostel-scratch ()
    "Open the dedicated scratch terminal in the selected frame."
    (require 'ghostel)
    (let ((ghostel-buffer-name "*ghostel-scratch*")
          (default-directory (expand-file-name "~/"))
          (display-buffer-alist nil))
        (ghostel)))

(defun +hide-ghostel-side-window ()
    "Hide Ghostel side windows when the minibuffer opens."
    (when (featurep 'ghostel)
        (dolist (buffer (ghostel-buffer-list))
            (when-let* ((window (get-buffer-window buffer)))
                (when (window-parameter window 'window-side)
                    (quit-window nil window))))))

(add-hook 'minibuffer-setup-hook #'+hide-ghostel-side-window)
