;;; .config/doom/lisp/funcs.el -*- lexical-binding: t; -*-

(defun dm/vterm-no-evil ()
  "Open Vterm without Evil in the current window.
Added 2026-12-11."
  (interactive)
  (+vterm/here t)
  (evil-local-mode -1))

(defun dm/vterm-standalone (&optional display)
  "Open a frame, launch a full vterm window, and exit Emacs when vterm closes."
  ;; want this to behave like regular term, so add a hook to close frame when
  ;; you close vterm
  (let ((display (or display (getenv "DISPLAY"))))
    (with-selected-frame (make-frame-on-display display)
      (dm/vterm-no-evil)
      (let ((frame (selected-frame)))
        (with-current-buffer (window-buffer)
          (add-hook 'vterm-exit-functions
                    (lambda (&rest _)
                      (when (frame-live-p frame)
                        (delete-frame frame)))
                    ;; use default hook ordering (nil) and make it local to new buffer (t)
                    nil t))))))

(defun dm/eshell-no-evil ()
  "Open Eshell without Evil in the current window.
Added 2026-12-11."
  (interactive)
  (+eshell/here)
  (evil-local-mode -1))

(defun dm/eshell-standalone (&optional display)
  "Open a frame, launch a full eshell window, and exit Emacs when eshell closes."
  ;; want this to behave like regular term, so add a hook to close frame when
  ;; you close eshell
  (let ((display (or display (getenv "DISPLAY"))))
    (with-selected-frame (make-frame-on-display display)
      (dm/eshell-no-evil)
      ;; eshell doesn't expose an exit hook like vterm so we've got to do it this way
      (with-current-buffer (window-buffer)
        (setq-local eshell-kill-on-exit t)
        (let ((frame (selected-frame)))
          (add-hook 'kill-buffer-hook
                    (lambda ()
                      (when (frame-live-p frame)
                        (delete-frame frame)))
                    ;; use default hook ordering (nil) and make it local to new buffer (t)
                    nil t))))))

(provide 'dm/funcs)
