;;; .config/doom/lisp/keybinds.el -*- lexical-binding: t; -*-
(require 'dm/funcs "funcs")

(require 'dm/desktop "desktop")

;; 2025-07-13: adding back in jk remap
(setq evil-escape-key-sequence "jk")

;;; DOCUMENT-RELATED
;; 2026-10-27: add a way to do occur with convenient keybind
(after! pdf-view
  ;; Search all occurrences in the current PDF.
  (map! :map pdf-view-mode-map
        :localleader
        :desc "Search PDF occurrences"
        "s" #'pdf-occur))

(after! emureader
  (map! :map emureader-mode-map
        :n "n" #'emureader-next-page
        :n "p" #'emureader-previous-page
        :n "j" #'emureader-scroll-down-or-next-page
        :n "k" #'emureader-scroll-up-or-prev-page))

;; ledger-mode: Make C-p go to previous uncleared and C-n go to next uncleared.
(map! :mode 'ledger-mode
      (:desc "Previous uncleared trans" :n "C-p" #'ledger-navigate-previous-uncleared
       :desc "Next uncleared trans" :n "C-n" #'ledger-navigate-next-uncleared))

;; org mode
(map! :map org-mode-map
      :desc "Move timestamp down a day" :n "C-k" #'org-timestamp-down-day
      :desc "Move timestamp up a day" :n "C-j" #'org-timestamp-up-day)

(map! :map org-mode-map
      :prefix ("C-c T" . "Org Transclusion")
      :desc "Toggle mode"  "t" #'org-transclusion-mode
      :desc "Add"          "a" #'org-transclusion-add
      :desc "Go to source" "o" #'org-transclusion-move-to-source
      :desc "Refresh"      "g" #'org-transclusion-refresh
      :desc "Live edit"    "e" #'org-transclusion-live-sync-start)

;; 2026-12-16: updating the insert date keybind
(map! :desc "Insert today's date at point"
      "C-c d" #'dm/insert-date)

;; 2026-12-16: Alias the native Calc dispatch prefix.
(map! :desc "Calc dispatch (calc, quick calc, keypad, and more)"
      "C-c c" #'calc-dispatch)

;;; WINDOW STUFf
;; winner mode
(map! :leader
      (:prefix ("w" . "window")
       :desc "Winner redo" "<right>" #'winner-redo
       :desc "Winner undo" "<left>" #'winner-undo))

;; 2024-09-10: golden-ratio: hook into window move commands to do auto resizing
;; TODO: do this in a better way where it just hooks in after an evil window jump command
(map! :mode 'golden-ratio-mode
      :leader
      (:prefix ("w" . "Golden ratio window functions")
       :desc "Move to right window" "l" (cmd! (evil-window-right 1) (golden-ratio))
       :desc "Move to left window"  "h" (cmd! (evil-window-left 1) (golden-ratio))
       :desc "Move to upper window" "k" (cmd! (evil-window-up 1) (golden-ratio))
       :desc "Move to lower window" "j" (cmd! (evil-window-down 1) (golden-ratio))
       :desc "Toggle golden ratio"  "t" #'golden-ratio-mode))

;; 2026-10-26: Doom shortcut for toggling thru opacity: SPC t T
(map! :leader
      :desc "Cycle background opacity"
      "t T" #'my/cycle-opacity)


;;; MULTIMEDIA
;; emms + mpvi
(map! :leader
      (:prefix ("e" . "music")
       :desc "Playlist"            "a" #'emms-playlist-mode-go
       :desc "Pause/resume"        "x" #'emms-pause
       :desc "Stop"                "s" #'emms-stop
       :desc "Previous"            "p" #'emms-previous
       :desc "Next"                "n" #'emms-next
       :desc "Play file"           "o" #'emms-play-file
       :desc "Play directory"      "r" #'emms-play-directory-tree
       :desc "Add directory"       "R" #'emms-add-directory-tree))


;;; DEVELOPMENT
;; 2026-10-19: keybind for codex
(map! :leader
      :prefix ("a" . "AI")
      :desc "Open codex" "c" #'codex
      :desc "Codex commands" "C" #'codex-transient)

;; 2026-12-14: keybinds for vc/fossil
(map! :leader
      (:prefix ("v" . "version control")
       :desc "VC status"        "s" #'vc-dir
       :desc "Next action"      "v" #'vc-next-action
       :desc "Diff"             "d" #'vc-diff
       :desc "File history"     "l" #'vc-print-log
       :desc "Repository log"   "L" #'vc-print-root-log
       :desc "Annotate"         "a" #'vc-annotate
       :desc "Previous version" "p" #'vc-revision-other-window
       :desc "Revert file"      "r" #'vc-revert
       :desc "Update"           "u" #'vc-update

       (:prefix ("f" . "fossil")
        :desc "Add/remove"              "a" #'dm/fossil-addremove
        :desc "Dry run of addremove"    "A" #'dm/fossil-addremove-dry-run
        :desc "Changes"                 "s" #'dm/fossil-changes
        :desc "Fossil UI"               "w" #'dm/fossil-ui)))


;;; IRC
;; erc
(map! :localleader
      (:prefix ("i" . "IRC (ERC) control")
       :desc "Switch to ERC buffer" "s" #'erc-switch-to-buffer))


;;; Desktop stuff
(map! (:prefix ("C-c b" . "BSPWM and Desktop")
       :desc "Rename/restore BSPWM desktop" "r" #'dm/bspwm-rename-desktop
       :desc "Reset recorded names" "R" #'dm/bspwm-reset-desktop-names))


;;; SEARCH
(map! :leader
      :desc "WordReference Spanish"
      "s w" #'dm/wordreference-spanish)


(provide 'dm/keybinds)
