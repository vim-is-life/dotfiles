;;; .config/doom/lisp/funcs.el -*- lexical-binding: t; -*-

(require 'browse-url)
(require 'url-util)
(require 'eww)

;;; MISC UTILITY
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

;; Insert the current date in ISO format.
(defun dm/insert-date ()
  "Insert the current local date in YYYY-MM-DD format."
  (interactive)
  (insert (format-time-string "%Y-%m-%d")))

;; Use comint to process terminal escapes in rsync output
(defun dm/dirvish-rsync-carriage-motion (orig proc output)
  "Interpret carriage returns in Dirvish rsync output."
  (let ((start (marker-position (process-mark proc)))
        (rsync-p (eq (nth 3 (process-get proc 'details))
                     'rsync)))
    ;; Let Dirvish insert the output normally before processing it.
    (funcall orig proc output)
    ;; Only rsync's progress output needs carriage-return handling.
    (when (and rsync-p
               (buffer-live-p (process-buffer proc)))
      (with-current-buffer (process-buffer proc)
        ;; Permit rewriting progress lines in a read-only buffer.
        (let ((inhibit-read-only t))
          ;; Replace previous progress text instead of accumulating ^M lines.
          (comint-carriage-motion
           start (marker-position (process-mark proc))))))))



;;; FOSSIL 
(defun dm/fossil-run (arguments)
  "Run Fossil with ARGUMENTS from the checkout root."
  (let ((default-directory
         (or (locate-dominating-file default-directory ".fslckout")
             (locate-dominating-file default-directory "_FOSSIL_")
             (user-error "Not inside a Fossil checkout"))))
    (compile (concat "fossil " arguments))))

(defun dm/fossil-addremove ()
  "Discover new and missing files in the Fossil checkout."
  (interactive)
  (dm/fossil-run "addremove --dotfiles"))

(defun dm/fossil-addremove-dry-run ()
  "Preview new and missing files."
  (interactive)
  (dm/fossil-run "addremove --dotfiles --dry-run"))

(defun dm/fossil-changes ()
  "Show pending Fossil changes."
  (interactive)
  (dm/fossil-run "changes"))

(defun dm/fossil-ui ()
  "Launch the Fossil web interface."
  (interactive)
  (dm/fossil-run "ui"))


;;; SEARCH
(defun dm/wordreference-spanish (word)
  "Look up WORD on WordReference in a private LibreWolf window."
  (interactive
   (list (read-string "English → Spanish: "
                      (thing-at-point 'word t))))
  (start-process
   "wordreference" nil
   "librewolf" "--private-window"
   (concat "https://www.wordreference.com/enes/"
           (url-hexify-string word))))

(defun dm/biblegateway (search-descriptor version &optional use-librewolf)
  "Browse SEARCH-DESCRIPTOR on BibleGateway using translation VERSION.
With a prefix argument USE-LIBREWOLF, browse using a private LibreWolf on the
home profile. Otherwise, open the page in an EWW window."
  (interactive
   (list (read-string "Passage: ")
         (completing-read "Translation (default NBLA): "
                          '("NBLA" "NVI" "RVR1960" "ESV" "KJV" "NASB")
                          nil t nil nil "NBLA")
         current-prefix-arg))
  (let ((url (format "https://www.biblegateway.com/passage/?search=%s&version=%s"
                     (url-hexify-string search-descriptor)
                     (url-hexify-string version))))
    (if use-librewolf
        (start-process "biblegateway" nil
                       "librewolf" "-P" "home" "--private-window" url)
      (eww url))))

(provide 'dm/funcs)
