;;; +commands.el --- Autoloaded leader commands -*- lexical-binding: t; -*-

(defun +open-ghostel-here ()
    "Open a Ghostel terminal in the current window."
    (interactive)
    (let ((display-buffer-alist nil))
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

(defun +copy-file-path (&optional relative)
    "Copy the current file's path.  If RELATIVE, use the project root."
    (interactive)
    (let ((path (buffer-file-name (buffer-base-buffer))))
        (unless path
            (user-error "Current buffer is not visiting a file"))
        (when relative
            (let ((project (project-current nil (file-name-directory path))))
                (unless project
                    (user-error "Current file is not in a project"))
                (setq path (file-relative-name path (project-root project)))))
        (kill-new path)
        (message "Copied path: %s" path)))

(defun +copy-project-relative-file-path ()
    "Copy the current file's path relative to the project root."
    (interactive)
    (+copy-file-path t))
