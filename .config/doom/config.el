;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Daunovan McCullough"
      user-mail-address "dmccu2@uic.edu")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; 2024-12-10: setting default font to sexy berkeley mono
(setq doom-font (font-spec :family "Berkeley Mono" :size 15.0 :weight 'semi-bold))

;; 2026-12-04: setting variable pitch font (requires "fonts-ibm-plex" on debian)
(defvar my/variable-pitch-spacing 0.2
  "Spacing to use for variable pitch fonts")
(defvar my/variable-pitch-font-name
  ;; NOTE / FIXME: intent of the bottom is to select font with fallback. it
  ;;     currently only works when eval'd interactively and not when eval'd on load.
  ;;     intution: because i start emacs as a daemon, `font-family-list` is not
  ;;     returning the full list of fonts that i would expect it to because there is
  ;;     not created frame when func is called. This could likely be fixed by
  ;;     defering font selection until we have a frame, but i don't have time to do
  ;;     this right now where i can actually look it over instead of slopping it, so
  ;;     i just hardcode font for now.
  ;; (seq-find (lambda (fam) (member fam (font-family-list)))
  ;;           '("IBM Plex Serif"          ; needs "fonts-ibm-plex" on deb
  ;;             "C059" "P052" 
  ;;             "DejaVu Serif" "Noto Serif"))
  "IBM Plex Serif"
  "Font name to use for variable pitch. Search for (in order) IBM Plex Serif,
C059, P052, and then some fallback fonts if we can't find those.")
(setq doom-variable-pitch-font (font-spec :family my/variable-pitch-font-name :size 28 :weight 'medium))
(add-hook 'variable-pitch-mode-hook     ; also let's set line spacing while we're at it
          (lambda ()
            (setq-local line-spacing
                        (when variable-pitch-mode my/variable-pitch-spacing))))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-gruvbox
      doom-gruvbox-brighter-comments t)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
;; 2024-09-18: changing to regular line numbers because can use gsj and gsk and family to get an indicator and then jump to line
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;;; Adding my own custom configs in separate files
(add-to-list 'load-path
             (expand-file-name "lisp" doom-user-dir))

(require 'dm/funcs "funcs")

;; 2026-12-07: Enabling windmove to slowly start moving to vanilla emacs
(windmove-default-keybindings)

;;; 2026-10-26: adding functionality to cycle opacity
;; Opacity levels, in the order we want to cycle through.
(defvar my/opacity-levels '(98 100 95 90 87)
  "Background opacity levels for graphical Emacs.")

;; Cycle to the next opacity level.
(defun my/cycle-opacity ()
  "Cycle through the configured background opacity levels."
  (interactive) ; Allow invocation via M-x or keybinding.

  ;; Transparency is controlled by Alacritty in terminal Emacs.
  (if (not (display-graphic-p))
      (message "Opacity cycling requires GUI Emacs.")

    ;; Read current opacity, then find the next value.
    (let* ((current (or (frame-parameter nil 'alpha-background) 100))
           (next (or (cadr (member current my/opacity-levels))
                     (car my/opacity-levels))))

      ;; Apply opacity to the current frame.
      (set-frame-parameter nil 'alpha-background next)
      (message "Emacs opacity: %d%%" next))))

;; Start new frames at 75% opacity.
(setf (alist-get 'alpha-background default-frame-alist) (car my/opacity-levels))

;; Apply 75% opacity to the existing GUI frame.
;; (when (display-graphic-p)
;;   (set-frame-parameter nil 'alpha-background 75))


;;; 2026-11-05: maybe it is not so nice to automatically make noise edits... whoops
;; function for making sure the line endings are always compatible
;; (defun no-junk-please-were-unixish ()
;;   (let ((coding-str (symbol-name buffer-file-coding-system)))
;;     (when (string-match "-\\(?:dos\\|mac\\)$" coding-str)
;;       (set-buffer-file-coding-system 'unix))))
;; (add-hook 'find-file-hook 'no-junk-please-were-unixish) ;; call the function defined earlier i believe this is doing

;;; Miscellaneous config
;; 2026-12-09: registering our dictionaries we will use
(after! spell-fu
  (setq ispell-program-name "aspell"
        ispell-dictionary "en_US")

  (defun my/spell-fu-register-dictionaries ()
    "Add the spell-fu dictionaries for checking in English and Spanish. I
somehow find that this plays best if we do something like the following to
ensure personal dictionaries are set first:

[ -e \"$dir/.aspell.en.pws\" ] ||
    printf \"personal_ws-1.1 en 0\\n\" > \"$EMACSDIR/.aspell.en.pws\"

[ -e \"$dir/.aspell.es.pws\" ] ||
    printf \"personal_ws-1.1 es 0\\n\" > \"$EMACSDIR/.aspell.es.pws\""
    (dolist (lang '("en_US" "es"))
      (spell-fu-dictionary-add
       (spell-fu-get-ispell-dictionary lang))))

  (add-hook 'spell-fu-mode-hook
            #'my/spell-fu-register-dictionaries))

(setq lsp-tex-server 'texlab)   ; latex lsp

;; elfeed
(add-hook! 'elfeed-search-mode-hook 'elfeed-update)

;; vterm
(setq vterm-shell "/usr/bin/zsh")

;; docview settings
(setq doc-view-continuous t)

;; 2026-11-11: dirvish -- change default rsync args
(setq dirvish-rsync-args '("--archive"
                           "--recursive"
                           "--verbose"
                           "-h"
                           ;; "--compress"  ; may not need this if just doing lecture videos
                           "--info=progress2"))

;; 2024-12-04: display time and doom modeline settings
(display-time-mode 1)                                     ; set display-time mode to be on for time in modeline
(setq display-time-24hr-format t
      display-time-mail-string "")
(setq doom-modeline-buffer-file-name-style 'buffer-name  ; only show unique buffer names
      doom-modeline-major-mode-icon t                    ; show an icon for filetype
      doom-modeline-enable-word-count t                  ; enable word count on selections
      doom-modeline-continuous-word-count-modes          ; show word count all the time for these modes
      '(markdown-mode gfm-mode org-mode))

;;; document tools
;; 2026-10-27: add a way to do occur with convenient keybind
(after! pdf-view
  ;; Search all occurrences in the current PDF.
  (map! :map pdf-view-mode-map
        :localleader
        :desc "Search PDF occurrences"
        "s" #'pdf-occur))

;; 2026-12-04: trying emureader for document viewing now
(defun my/emureader-modeline ()
  (setq-local mode-line-format
              '(" %b "
                mode-line-position
                " "
                mode-name)))
(use-package! emureader
  ;; override pdf-tools as reader for pdfs
  :defer t
  ;; doesn't seem to work like i want it to for some reason...
  ;; :hook (nov-mode . evil-emacs-state) 
  :init
  (add-hook 'emureader-mode-hook #'my/emureader-modeline t)
  (add-to-list 'auto-mode-alist
               '("\\.pdf\\'" . emureader-mode))
  (after! pdf-tools
    (add-to-list 'magic-mode-alist
                 '("%PDF" . emureader-mode)))
  :config
  (map! :map emureader-mode-map
        :n "n" #'emureader-next-page
        :n "p" #'emureader-previous-page
        :n "j" #'emureader-scroll-down-or-next-page
        :n "k" #'emureader-scroll-up-or-prev-page))

;; 2026-12-04: using nov for epubs 
(use-package! nov
  :mode ("\\.epub\\'" . nov-mode)
  ;; doesn't seem to work like i want it to for some reason...
  ;; :hook (nov-mode . evil-emacs-state) 
  :config
  (setq nov-text-width 80))


;; 2026-12-04: diable ivy in compilation mode
(after! ivy
  (define-key global-map [remap compile] nil))

;;; EMMS
(after! emms
  (require 'emms-mpris)
  (require 'emms-setup)
  (require 'emms-player-mpv)

  (emms-all)

  (setq emms-source-file-default-directory
        (expand-file-name "~/Music/")

        emms-playlist-buffer-name "*Music*"
        emms-info-asynchronously t
        emms-source-file-directory-tree-function 'emms-source-file-directory-tree-find
        emms-player-list '(emms-player-mpv)

        emms-player-mpv-parameters
        '("--quiet"
          "--no-config"
          "--no-audio-display"
          "--force-window=no"
          "--no-resume-playback"))
  (emms-mpris-enable))

;; stuff for c
(after! ccls
  (setq ccls-initialization-options '(:index (:comments 2) :completion (:detailedLabel t)))
  (set-lsp-priority! 'ccls 2)
  (set-formatter! 'my-clang-fmt
    '("clang-format --style=\"{BasedOnStyle: llvm, IndentWidth: 4}\"")))
                                        ; optional as ccls is the default in Doom

;; 2024-09-09 golden ratio
(use-package golden-ratio
  ;; :hook (after-init . golden-ratio-mode)
  ;; :custom (golden-ratio-exclude-buffer-names '("doom:scratch"))
  :custom (golden-ratio-exclude-modes '(occur-mode calendar-mode))
  :custom (golden-ratio-exclude-buffer-regexp '(".*repl.*"
                                                "*doom:.*"))
  :config (setq golden-ratio-auto-scale t))

;; 2024-09-15: configuring dirvish quick access entries
(after! dirvish
  (setq dirvish-quick-access-entries
        `(("h" "~/"                                "Home")
          ("e" ,user-emacs-directory               "Emacs user directory")
          ("e" "~/.dotfiles/.config/doom/"         "Doom user directory")
          ("c" "~/code/"                           "Code")
          ("d" "~/Downloads/"                      "Downloads")
          ("D" "~/Documentation/"                  "Program and language documentation")
          ("x" "~/.dotfiles/"                      "Dotfiles")
          ("m" ,(concat "/media/" user-login-name) "Mounted drives")
          ("l" "~/Music/"                          "Local music")
          ("M" ,(concat "/media/" user-login-name
                        "/escudo/Music/")          "Music on drive")
          ("t" "~/.local/share/Trash/files/"       "Trash"))))

;; 2025-02-03: adding ledger reports that i commonly use
;; want to add a report for budget, for checking card, and for seeing real checking vs real card
(after! ledger
  (push `("bal (budget)" ,(concat "%(binary) -f %(ledger-file) bal -b "
                                  (format-time-string "%Y") ;sanity check to make sure my years are not typo
                                  " Liabilities Budget Checking"))
        ledger-reports)
  (push `("reg (cards)" ,(concat "%(binary) -f %(ledger-file) reg -b "
                                 (format-time-string "%Y") ;sanity check to make sure my years are not typo
                                 " --tail 20 Liabilities"))
        ledger-reports))


;;; org settings
(after! org
  ;; 2026-05-03
  (setq org-clock-sound "~/Music/MASTER BOOT RECORD - C-DEFRAG/mbr-timer-end-sound.wav")

  ;; 2026-01-30: fixing python error with org babel
  (setq org-babel-python-command "python3")

  ;; 2026-01-14: setting tags up
  ;; ; high level categories, mutually exclusive
  ;; ; different classes something could be for in school
  (setq org-tag-alist '((:startgroup . nil)
                        ("career_prep" . ?c) ("personal" . ?p)
                        ("school" . ?s) ("work" . ?w)
                        (:endgroup . nil)
                        (:startgroup . nil)
                        ("anth100" . ?a) ("cs341" . ?d) ("cs377" . ?t)
                        ("eaes101" . ?e) ("hon301" . ?h) ("math220" . ?m)
                        (:endgroup . nil)
                        (:startgroup . nil)
                        ("noexport" . ?n)
                        (:endgroup . nil)))
  ;; 2026-01-14: setting stop clock on idle
  (setq
   ;; consider X mins of no emacs interaction to mark you 'idle'
   org-clock-idle-time 60
   ;; after this many seconds of being marked idle, clockout automatically
   ;; org-clock-auto-clockout-timer (* 60 5)
   )
  ;; (org-clock-auto-clockout-insinuate)
  )

;; 2025-02-25: setting my todo keywords
(after! org
  (setq org-todo-keywords '((sequence
                             "TODO(t)" "PLAN(p)" "PROJ(j)" "LOOP(r)" "STARTED(s)"
                             "|" "DONE(d)" "NOFINISH(n)")
                            (sequence "[ ](T)" "[-](S)" "[?](W)" "|" "[X](D)" "[!](N)"))
        org-agenda-start-on-weekday 1))

;; 2025-01-27: changed this to try to fix the org-font-lock error because i read
;; this might help. this is where i found it out:
;; https://old.reddit.com/r/emacs/comments/t1zfgj/file_mode_specification_error_failed_to_define/
;; 2025-05-26: set all files to archive to archive.org in org dir
(setq org-ellipsis " ▼ "
      org-image-actual-width 500
      org-log-done 'time
      org-hide-emphasis-markers t
      org-agenda-todo-ignore-deadlines 'near
      org-agenda-todo-ignore-scheduled 'future
      org-archive-location (concat org-directory ".archive.org::datetree/* Finished Tasks"))

;; ox-reveal settings
(setq org-reveal-root "https://cdn.jsdelivr.net/npm/reveal.js")

;; org-pomodoro settings
(setq org-pomodoro-length 25)

;; 2026-10-30: org icalendar export configuration
(after! ox-icalendar
  (setq org-icalendar-timezone "America/Chicago"
        org-icalendar-date-time-format ";TZID=%Z:%Y%m%dT%H%M%S"
        org-icalendar-store-UID t
        org-icalendar-include-todo nil
        org-icalendar-alarm-time 30))

;;; calc settings
(after! calc
  (use-package! calc-rref)
  (setq calc-prefer-frac t
        calc-symbolic-mode t
        calc-float-format '(fix 5)
        calc-internal-prec 50
        calc-kill-line-numbering nil))

;; 2025-03-06 irc (ERC client) config
(setq erc-nick "segfault8989"
      ;; Join the #emacs and #erc channels whenever connecting to Libera.Chat.
      erc-autojoin-channels-alist '(("Libera.Chat"
                                     "#commonlisp"
                                     "#django"
                                     "#emacs"
                                     "#emacs-social"
                                     "#emacs-til"
                                     "#erc"
                                     "##esp8266"
                                     "#hardware"
                                     "#lisp"
                                     "#lua"
                                     "#web"))
      ;; Rename server buffers to reflect the current network name instead of
      ;; SERVER:PORT (e.g., "Libera.Chat" instead of "irc.libera.chat:6667").
      erc-rename-buffers t
      ;; Interpret mIRC-style color commands in IRC chats
      ;; erc-interpret-mirc-color t
      ;; Kill buffers for channels after /part
      erc-kill-buffer-on-part t
      ;; Kill buffers for private queries after quitting the server
      erc-kill-queries-on-quit t
      ;; Kill buffers for server messages after quitting the server
      erc-kill-server-buffer-on-quit t
      ;; type of messages to hide
      erc-hide-list '("JOIN" "QUIT"))

;; 2025-03-06: changing eww to search with my searxng by default
(setq eww-search-prefix "http://localhost:6969/search?q=")

;; 2026-09-21: trying to set up local ai coding
(after! gptel
  (setq gptel-backend
        (gptel-make-ollama
            "Ollama"
          :host "arctic:11434"
          :stream t
          :models '(qwen2.5-coder:7b
                    qwen2.5-coder:14b
                    llama3:8b)))

  (setq gptel-model 'qwen2.5-coder:7b)) 

;; 2026-10-19: codex integration
(use-package! codex
  :commands (codex codex-send-command
                   codex-toggle codex-transient))

;;; 2024-08-19 howm notetaking system config
(use-package! howm
  ;; :mode ("_howm\\.org\\'" . howm-mode)
  :config (progn
            (setq
             howm-file-ext "_howm.org"
             howm-directory "~/howm/"
             howm-keyword-file (expand-file-name ".howm-keys" howm-directory)
             howm-history-file (expand-file-name ".howm-history" howm-directory)
             howm-file-name-format (concat "%Y/%m/%Y-%m-%d-%H%M%S"
                                           howm-file-ext))
            ;; look at enabling these if howm gets slow.
            ;; see page 70 on tutorial
            ;; howm-view-use-grep t                         ; use external grep
            ;; howm-menu-refresh-after-save nil
            ;; howm-menu-expiry-hours 1                     ; cache menu for n hours
            ;; howm-menu-file "000-00-00-000000.txt"        ; don't *search*
            (add-hook 'org-mode-hook 'howm-mode)))

;;; org ref stuff
(after! org-ref-ivy
  (setq org-ref-insert-link-function 'org-ref-insert-link-hydra/body
        org-ref-insert-cite-function 'org-ref-cite-insert-ivy
        org-ref-insert-label-function 'org-ref-insert-label-link
        org-ref-insert-ref-function 'org-ref-insert-ref-link
        org-ref-cite-onclick-function (lambda (_)
                                        (org-ref-citation-hydra/body))))
(after! org-ref-refproc
  (setq bibtex-completion-notes-template-multiple-files "* ${author-or-editor}, ${title}, ${journal}, (${year}) :${=type=}: \n\nSee [[cite:&${=key=}]]\n"
        bibtex-completion-additional-search-fields '(keywords)
        bibtex-completion-display-formats
        '((article       . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${journal:40}")
          (inbook        . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} Chapter ${chapter:32}")
          (incollection  . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
          (inproceedings . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
          (t             . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*}"))
        bibtex-completion-pdf-open-function (lambda (fpath) (call-process "open" nil 0 nil fpath)))
  (setq bibtex-dialect 'biblatex))
;; (setq org-latex-pdf-process
;;       '("latexmk -f -pdf -%latex -shell-escape -interaction=nonstopmode -output-directory=%o %f"))

;; 2025-12-02: adding org drill stuff
(setq org-drill-add-random-noise-to-intervals-p t)

;;; Keybinds
;; 2025-07-13: adding back in jk remap
(setq evil-escape-key-sequence "jk")

;; winner mode
(map! :leader
      (:prefix ("w" . "window")
       :desc "Winner redo" "<right>" #'winner-redo
       :desc "Winner undo" "<left>" #'winner-undo))

;; emms + mpvi
;;; EMMS + mpvi controls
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

;; ledger-mode: Make C-p go to previous uncleared and C-n go to next uncleared.
(map! :mode 'ledger-mode
      (:desc "Previous uncleared trans" :n "C-p" #'ledger-navigate-previous-uncleared
       :desc "Next uncleared trans" :n "C-n" #'ledger-navigate-next-uncleared))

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

;; 2024-09-11: adding keymap for inserting date regardless of mode
(map! :desc "Insert the current date"
      :i "C-d"
      (cmd! (insert (string-trim (shell-command-to-string "date '+%Y-%m-%d'")))))

;; org mode
(map! :map org-mode-map
      :desc "Move timestamp down a day" :n "C-k" #'org-timestamp-down-day
      :desc "Move timestamp up a day" :n "C-j" #'org-timestamp-up-day)

;; erc
(map! :localleader
      (:prefix ("i" . "IRC (ERC) control")
       :desc "Switch to ERC buffer" "s" #'erc-switch-to-buffer))

;; 2026-10-19: keybind for codex
(map! :leader
      :prefix ("a" . "AI")
      :desc "Open codex" "c" #'codex
      :desc "Codex commands" "C" #'codex-transient)


;; 2026-10-26: Doom shortcut for toggling thru opacity: SPC t T
(map! :leader
      :desc "Cycle background opacity"
      "t T" #'my/cycle-opacity)
