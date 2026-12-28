;;; terminal.el --- Ghostel terminal setup and commands -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  :commands (ghostel)
  :custom
  (ghostel-module-auto-install 'download)
  :hook (ghostel-mode . (lambda ()
                          ;; TODO: Remove this wrapping workaround once Ghostel
                          ;; includes https://redirect.github.com/dakra/ghostel/pull/869.
                          (visual-line-mode -1)
                          (setq-local truncate-lines t))))

(use-package ghostel-project
  :commands (ghostel-project ghostel-project-buffer-list))

;; Use Ghostel for project shells.
(with-eval-after-load 'project
  (keymap-set project-prefix-map "s" #'ghostel-project))

(defun +toggle-ghostel ()
  "Toggle a Ghostel terminal for the current project in a bottom side window."
  (interactive)
  (if-let* ((window (seq-some (lambda (buffer)
                                (let ((window (get-buffer-window buffer)))
                                  (and window
                                       (window-parameter window 'window-side)
                                       window)))
                              (ghostel-project-buffer-list))))
      (quit-window nil window)
    (let ((display-buffer-alist
           (cons '("\\`\\*.*ghostel.*\\*" (display-buffer-in-side-window)
                   (side . bottom)
                   (window-height . 0.3))
                 display-buffer-alist)))
      (ghostel-project))))
