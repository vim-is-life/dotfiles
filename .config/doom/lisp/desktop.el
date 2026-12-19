;;; .config/doom/lisp/desktop.el -*- lexical-binding: t; -*-

;;; BSPWM desktop management
(defvar dm/bspwm-desktop-names nil
  "Alist mapping BSPWM desktop IDs to their original names.")

(defun dm/bspwm-clear-original-desktop-names ()
  "Clear the stored original desktop names. Potential use case is if original
names went bad for some reason, then you try to reset the names to the right
ones and then clear the borked stored originals."
  (interactive)
  (setf dm/bspwm-desktop-names nil))

(defun dm/bspc (command)
  "Execute a bspc COMMAND and return its trimmed output."
  (with-temp-buffer
    (unless (eq 0 (apply #'call-process "bspc" nil t nil
                         (split-string-and-unquote command)))
      (user-error "bspc: %s" (buffer-string)))
    (string-trim (buffer-string))))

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
    (setf (alist-get id dm/bspwm-desktop-names nil nil #'equal)
          original)))


(provide 'dm/desktop)
