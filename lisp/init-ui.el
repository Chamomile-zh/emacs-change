;; init-ui.el --- Better lookings and appearances.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure themes, frames, line numbers and display behavior.

;;; Code:

(eval-when-compile
  (require 'init-const)
  (require 'init-custom))

;; Optimization
(setq-default cursor-in-non-selected-windows nil)
(setq highlight-nonselected-windows nil)

(setq fast-but-imprecise-scrolling t)
(setq redisplay-skip-fontification-on-input t)

;; Disable Bidirectional Text Scanning
(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

;; Inhibit resizing frame
(setq frame-inhibit-implied-resize t
      frame-resize-pixelwise t)

;; Initial frame
(setq initial-frame-alist '((top . 0.5)
                            (left . 0.5)
                            (width . 0.7)
                            (height . 0.85)
                            (fullscreen)))

;; Background opacity: 100 is fully opaque.  Apply to existing GUI frames
;; as well as frames created after startup.
(setf (alist-get 'alpha-background default-frame-alist) 90)
(dolist (frame (frame-list))
  (when (display-graphic-p frame)
    (set-frame-parameter frame 'alpha-background 90)))

;; Logo
(setq fancy-splash-image chamomile-logo)

;; Title
(setq frame-title-format '("Chamomile Emacs - %b")
      icon-title-format frame-title-format)

;; Theme
(if (chamomile-compatible-theme-p chamomile-theme)
    ;; Excellent themes
    (use-package doom-themes
      :functions (chamomile-compatible-theme-p
                  chamomile-load-theme
                  doom-themes-visual-bell-config)
      :init (chamomile-load-theme chamomile-theme t)
      :config (doom-themes-visual-bell-config))
  (progn
    (message "The current theme `%s' may be incompatible" chamomile-theme)
    (chamomile-load-theme chamomile-theme t)))

;; Make certain buffers grossly incandescent
(use-package solaire-mode
  :commands solaire-global-mode
  :init (solaire-global-mode 1)
  :config (add-to-list 'solaire-mode-remap-alist
                       '(ghostel-default . solaire-default-face)))

;; Mode-line
(use-package doom-modeline
  :custom
  (doom-modeline-icon chamomile-icon)
  (doom-modeline-minor-modes t)
  (doom-modeline-hud t)
  (doom-modeline-project-name nil)
  :hook after-init)

;; Hide mode-line in some modes
(if (fboundp 'mode-line-invisible-mode)
    ;; Built into Emacs 31+
    (use-package mode-line-invisible
      :ensure nil
      :hook ((eshell-mode
              ghostel-mode shell-mode term-mode
              embark-collect-mode pdf-annot-list-mode)))
  ;; Fall back to the hide-mode-line package
  (use-package hide-mode-line
    :hook ((eshell-mode
            ghostel-mode shell-mode term-mode
            embark-collect-mode pdf-annot-list-mode))))

;; Hide minor-modes lighters
(if (boundp 'mode-line-collapse-minor-modes)
    ;; Built into Emacs 31+
    (setq mode-line-collapse-minor-modes '(not markdown-ts-code-block-in-context-mode
                                               markdown-ts-in-table-mode))
  ;; A minor-mode menu for mode-line
  (use-package minions
    :custom (minions-prominent-modes '(markdown-ts-code-block-in-context-mode
                                       markdown-ts-in-table-mode))
    :hook after-init))

;; Icons
(use-package nerd-icons
  :commands nerd-icons-install-fonts
  :functions font-available-p
  :config
  ;; Install nerd fonts automatically ONLY in GUI
  (when (and (display-graphic-p)
             (not (font-available-p nerd-icons-font-family)))
    (nerd-icons-install-fonts t)))

;; Show line numbers
(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode
          conf-mode toml-ts-mode
          yaml-mode yaml-ts-mode)
         . display-line-numbers-mode)
  :init
  (setq-default display-line-numbers-type 'relative)
  (setq display-line-numbers-width-start t))

;; Suppress GUI features
(setq use-file-dialog nil
      use-dialog-box nil
      inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name
      inhibit-default-init t
      initial-scratch-message nil)
(unless (daemonp)
  (advice-add #'display-startup-echo-area-message :override #'ignore))

;; Display dividers between windows
(setq window-divider-default-places t
      window-divider-default-bottom-width 1
      window-divider-default-right-width 1)
(add-hook 'window-setup-hook #'window-divider-mode)

;; Easily adjust the font size in all frames
(use-package default-text-scale
  :hook (after-init . default-text-scale-mode)
  :bind (:map default-text-scale-mode-map
         ("s-="   . default-text-scale-increase)
         ("s--"   . default-text-scale-decrease)
         ("s-0"   . default-text-scale-reset)
         ("C-s-=" . default-text-scale-increase)
         ("C-s--" . default-text-scale-decrease)
         ("C-s-0" . default-text-scale-reset)))

;; Display time
(use-package time
  :init (setq display-time-default-load-average nil
              display-time-format "%H:%M"))

;; Scrolling
;; Scroll one line at a time (less "jumpy" than defaults)
(setq hscroll-step 1
      hscroll-margin 2
      scroll-step 1
      scroll-margin 0
      scroll-conservatively 100000
      scroll-preserve-screen-position t
      auto-window-vscroll nil
      ;; mouse
      mouse-wheel-scroll-amount-horizontal 1
      mouse-wheel-progressive-speed nil)

;; Smooth Scroll
(when emacs/>=29p
  (use-package ultra-scroll
    :custom
    (scroll-conservatively 3)
    (scroll-margin 0)
    :hook window-setup))

;; Use fixed pitch where it's sensible
(use-package mixed-pitch)

;; Display ugly ^L page breaks as tidy horizontal lines
(use-package page-break-lines
  :hook (after-init . global-page-break-lines-mode)
  :config (dolist (mode '(dashboard-mode emacs-news-mode))
            (add-to-list 'page-break-lines-modes mode)))

;; Display transient in the child frame
(use-package transient-posframe
  :functions childframe-completion-workable-p
  :commands transient-posframe-mode
  :custom
  (transient-mode-line-format nil)
  (transient-posframe-border-width posframe-border-width)
  (transient-posframe-parameters '((left-fringe . 8) (right-fringe . 8)))
  (transient-posframe-poshandler #'posframe-poshandler-frame-center)
  :custom-face
  (transient-posframe-border ((t (:inherit posframe-border :background unspecified))))
  :hook ((after-init server-after-make-frame)
         .
         (lambda ()
           "Display transient in the child frame if applicable."
           (if (childframe-completion-workable-p)
               (transient-posframe-mode 1)
             (transient-posframe-mode -1)))))

;; Ligatures support
(unless chamomile-prettify-symbols-alist
  (use-package composite
    :ensure nil
    :init (defvar composition-ligature-table (make-char-table nil))
    :hook ((prog-mode
            conf-mode nxml-mode markdown-mode markdown-ts-mode help-mode
            eshell-mode ghostel-mode shell-mode term-mode)
           .
           (lambda ()
             (setq-local composition-function-table composition-ligature-table)))
    :config
    ;; support ligatures, some toned down to prevent hang
    (let ((alist
           '((33  . ".\\(?:\\(==\\|[!=]\\)[!=]?\\)")
             (35  . ".\\(?:\\(###?\\|_(\\|[(:=?[_{]\\)[#(:=?[_{]?\\)")
             (36  . ".\\(?:\\(>\\)>?\\)")
             (37  . ".\\(?:\\(%\\)%?\\)")
             (38  . ".\\(?:\\(&\\)&?\\)")
             (42  . ".\\(?:\\(\\*\\*\\|[*>]\\)[*>]?\\)")
             ;; (42 . ".\\(?:\\(\\*\\*\\|[*/>]\\).?\\)")
             (43  . ".\\(?:\\([>]\\)>?\\)")
             ;; (43 . ".\\(?:\\(\\+\\+\\|[+>]\\).?\\)")
             (45  . ".\\(?:\\(-[->]\\|<<\\|>>\\|[-<>|~]\\)[-<>|~]?\\)")
             ;; (46 . ".\\(?:\\(\\.[.<]\\|[-.=]\\)[-.<=]?\\)")
             (46  . ".\\(?:\\(\\.<\\|[-=]\\)[-<=]?\\)")
             (47  . ".\\(?:\\(//\\|==\\|[=>]\\)[/=>]?\\)")
             ;; (47 . ".\\(?:\\(//\\|==\\|[*/=>]\\).?\\)")
             (48  . ".\\(?:x[a-zA-Z]\\)")
             (58  . ".\\(?:\\(::\\|[:<=>]\\)[:<=>]?\\)")
             (59  . ".\\(?:\\(;\\);?\\)")
             (60  . ".\\(?:\\(!--\\|\\$>\\|\\*>\\|\\+>\\|-[-<>|]\\|/>\\|<[-<=]\\|=[<>|]\\|==>?\\||>\\||||?\\|~[>~]\\|[$*+/:<=>|~-]\\)[$*+/:<=>|~-]?\\)")
             (61  . ".\\(?:\\(!=\\|/=\\|:=\\|<<\\|=[=>]\\|>>\\|[=>]\\)[=<>]?\\)")
             (62  . ".\\(?:\\(->\\|=>\\|>[-=>]\\|[-:=>]\\)[-:=>]?\\)")
             (63  . ".\\(?:\\([.:=?]\\)[.:=?]?\\)")
             (91  . ".\\(?:\\(|\\)[]|]?\\)")
             ;; (92 . ".\\(?:\\([\\n]\\)[\\]?\\)")
             (94  . ".\\(?:\\(=\\)=?\\)")
             (95  . ".\\(?:\\(|_\\|[_]\\)_?\\)")
             (119 . ".\\(?:\\(ww\\)w?\\)")
             (123 . ".\\(?:\\(|\\)[|}]?\\)")
             (124 . ".\\(?:\\(->\\|=>\\||[-=>]\\||||*>\\|[]=>|}-]\\).?\\)")
             (126 . ".\\(?:\\(~>\\|[-=>@~]\\)[-=>@~]?\\)"))))
      (dolist (char-regexp alist)
        (set-char-table-range composition-ligature-table (car char-regexp)
                              `([,(cdr char-regexp) 0 font-shape-gstring]))))
    (set-char-table-parent composition-ligature-table composition-function-table)))

(provide 'init-ui)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-ui.el ends here
