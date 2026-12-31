;;; .config/doom/lisp/desktop.el -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'subr-x)

;;; BSPWM desktop management
(defun dm/bspc (command)
  "Execute a bspc COMMAND and return its trimmed output."
  (with-temp-buffer
    (unless (eq 0 (apply #'call-process "bspc" nil t nil
                         (split-string-and-unquote command)))
      (user-error "bspc: %s" (buffer-string)))
    (string-trim (buffer-string))))

(defun dm/bspwm-load-original-desktop-names ()
  "Construct a desktop ID to original name alist from the environment."
  (let ((names (append
                (thread-first "MON_1_WORKSPACES"
                              getenv
                              (split-string nil t))
                (thread-first "MON_2_WORKSPACES"
                              getenv
                              (split-string nil t))))
        (ids (thread-first "bspc query -D"
                           shell-command-to-string
                           string-trim
                           split-string)))
    (unless (= (length ids) (length names))
      (user-error "BSPWM desktop count does not match original names"))
    (cl-mapcar #'cons ids names)))

(defvar dm/bspwm-desktop-names (dm/bspwm-load-original-desktop-names)
  "Alist mapping BSPWM desktop IDs to their original names.")

(defun dm/bspwm-reload-desktop-names! ()
  "Refresh the stored original BSPWM desktop name mapping."
  (interactive)
  (setf dm/bspwm-desktop-names
        (dm/bspwm-load-original-desktop-names)))

(defun dm/bspwm-current-desktop (&optional id)
  "Return the focused BSPWM desktop name, or its ID if ID is non-nil."
  (dm/bspc (if id
               "query -D -d focused"
             "query -D -d focused --names")))

(defun dm/bspwm-rename-desktop (restore)
  "Rename the focused desktop, or restore its name with a prefix argument."
  (interactive "P")
  (let* ((id (dm/bspwm-current-desktop t))
         (current (dm/bspwm-current-desktop))
         (original (alist-get id dm/bspwm-desktop-names
                              current nil #'equal))
         (name (if restore original
                 (read-string "Desktop name: " current))))
    (dm/bspc (format "desktop %s -n %S" id name))
    (message "BSPWM: Renamed %s → %s" current name)))


(provide 'dm/desktop)
