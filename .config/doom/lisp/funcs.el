;;; .config/doom/lisp/funcs.el -*- lexical-binding: t; -*-

(defun dm/vterm-no-evil ()
  "Open Vterm without Evil in the current window.
Added 2026-12-11."
  (interactive)
  (+vterm/here t)
  (evil-local-mode -1)
  ;; (delete-other-windows)
  t)

(defun dm/eshell-no-evil ()
  "Open Eshell without Evil in the current window.
Added 2026-12-11."
  (interactive)
  (+eshell/here)
  (evil-local-mode -1)
  ;; (delete-other-windows)
  t)


(provide 'dm/funcs)
