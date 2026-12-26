;;; terminal.el --- Ghostel terminal setup and commands -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  :commands (ghostel ghostel-buffer-list)
  :custom
  (ghostel-module-auto-install 'download)
  :hook (ghostel-mode . (lambda ()
                          ;; TODO: Remove this wrapping workaround once Ghostel
                          ;; includes https://redirect.github.com/dakra/ghostel/pull/869.
                          (visual-line-mode -1)
                          (setq-local truncate-lines t))))

(use-package ghostel-project
  :commands (ghostel-project ghostel-project-buffer-list))

;; Display Ghostel buffers in a bottom side window by default.
(add-to-list 'display-buffer-alist
             '("\\`\\*.*ghostel.*\\*" (display-buffer-in-side-window)
                (side . bottom)
                (window-height . 0.3)))

(defun +hide-ghostel-side-window ()
  "Hide Ghostel side windows without moving focus from the minibuffer."
  (when (featurep 'ghostel)
    ;; `quit-window' can select the window that originally opened the split.
    (save-selected-window
      (dolist (buffer (ghostel-buffer-list))
        (when-let* ((window (get-buffer-window buffer)))
          (when (window-parameter window 'window-side)
            (quit-window nil window)))))))

(add-hook 'minibuffer-setup-hook #'+hide-ghostel-side-window)

(defun +open-ghostel ()
  "Open Ghostel in the current window, starting in home if needed."
  (interactive)
  (let ((default-directory (expand-file-name "~/"))
        (display-buffer-alist nil))
    (ghostel)))

(defun +toggle-ghostel ()
  "Toggle a Ghostel terminal for the current project or directory."
  (interactive)
  (let* ((project (project-current))
         (buffers (if project
                       (ghostel-project-buffer-list)
                     (ghostel-buffer-list))))
    (if-let* ((window (seq-some (lambda (buffer) (get-buffer-window buffer))
                                buffers)))
        (quit-window nil window)
      (if project
          (ghostel-project)
        (ghostel)))))
