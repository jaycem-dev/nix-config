;;; +dired.el --- Directory browsing and file operations -*- lexical-binding: t; -*-

(add-hook 'dired-mode-hook #'hl-line-mode)

(use-package dired
    :hook ((dired-mode . auto-revert-mode)
           (dired-mode . dired-hide-details-mode)
           (dired-mode . (lambda () (setq-local delete-by-moving-to-trash t))))
    :custom
    (dired-auto-revert-buffer #'dired-directory-changed-p)
    (dired-kill-when-opening-new-dired-buffer t)
    (dired-listing-switches "-Al --group-directories-first")
    (dired-create-empty-file-in-current-directory t)
    (dired-mark-region 'line)
    :config
    (evil-define-key '(normal visual) dired-mode-map
        (kbd "m") #'dired-mark
        (kbd "M") #'dired-unmark-all-marks)

    (evil-define-key 'normal dired-mode-map
        (kbd "<left>") #'dired-up-directory
        (kbd "<right>") #'dired-find-file
        (kbd "a") #'dired-create-empty-file
        (kbd "A") #'dired-create-directory
        (kbd "y") #'dired-do-copy
        (kbd "r") #'dired-do-rename
        (kbd "d") #'dired-do-delete
        (kbd "TAB") #'dired-hide-details-mode))

(use-package diredfl
    :hook (dired-mode . diredfl-mode))

(use-package nerd-icons-dired
    :hook (dired-mode . nerd-icons-dired-mode))
