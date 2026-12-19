;;; .config/doom/lisp/desktop.el -*- lexical-binding: t; -*-

;;; BSPWM desktop management
(defvar dm/bspwm-desktop-names (make-hash-table :test 'equal)
  "Original names of renamed BSPWM desktops.")

(defun dm/bspc (command)
  "Execute a bspc COMMAND and return its trimmed output."
  (with-temp-buffer
    (unless (eq 0 (apply #'call-process "bspc" nil t nil
                         (split-string-and-unquote command)))
      (user-error "bspc: %s" (buffer-string)))
    (string-trim (buffer-string))))

(defun dm/bspwm-current-desktop (&optional id)
  "Return the focused BSPWM desktop name, or its ID if ID is non-nil."
  (dm/bspc (if id "query -D -d focused" "query -D -d focused --names")))

(defun dm/bspwm-rename-desktop (restore)
  "Rename the focused desktop, or restore its name with a prefix argument."
  (interactive "P")
  (let* ((id (dm/bspwm-current-desktop t))
         (current (dm/bspwm-current-desktop))
         (original (gethash id dm/bspwm-desktop-names current))
         (name (if restore original
                 (read-string "Desktop name: " current))))
    (dm/bspc (format "desktop %s -n %S" id name))
    (puthash id original dm/bspwm-desktop-names)))


(provide 'dm/desktop)
