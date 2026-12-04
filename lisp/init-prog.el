;; init-prog.el --- Initialize programming configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure shared programming tools and additional language modes.

;;; Code:

(eval-when-compile
  (require 'init-const)
  (require 'init-custom))

;; ---------------------------------------------------------------------------
;; Code Display & Utilities
;; ---------------------------------------------------------------------------

;; Prettify Symbols (e.g., display “lambda” as “λ”)
(use-package prog-mode
  :ensure nil
  :functions chamomile-treesit-available-p
  :hook (prog-mode . prettify-symbols-mode)
  :init
  (setq-default prettify-symbols-alist chamomile-prettify-symbols-alist)
  (setq prettify-symbols-unprettify-at-point 'right-edge))

;; Tree-sitter support
(when (chamomile-treesit-available-p)
  (if (boundp 'treesit-enabled-modes)
      ;; Built into Emacs 31+
      (use-package treesit
        :ensure nil
        :custom (treesit-enabled-modes t))
    ;; Automatic Tree-sitter grammar management
    (use-package treesit-auto
      :defines treesit-auto-langs
      :custom (treesit-auto-install 'prompt)
      :hook (after-init . global-treesit-auto-mode)
      :config
      ;; `rust-mode' will handle tree-sitter
      (delete 'rust treesit-auto-langs))))

;; Show function arglist or variable docstring
(when (childframe-workable-p)
  (use-package eldoc-mouse
    :functions childframe-workable-p
    :bind (:map emacs-lisp-mode-map
           ("C-h ." . eldoc-mouse-pop-doc-at-cursor)
           :map eglot-mode-map
           ("C-h ." . eldoc-mouse-pop-doc-at-cursor))
    :hook eglot-managed-mode
    :init
    ;; Since 31, tooltip is used to display help docs in elisp by default.
    ;; To avoid the conflicts, only enable <=30
    (unless emacs/>=31p
      (add-hook 'emacs-lisp-mode-hook 'eldoc-mouse-mode))))

;; Cross-referencing commands
(use-package xref
  :bind (("M-g ." . xref-find-definitions)
         ("M-g ," . xref-go-back))
  :custom
  ;; Use faster search tool
  (xref-search-program (if (executable-find "rg") 'ripgrep 'grep))
  ;; Select from xref candidates in minibuffer
  (xref-show-definitions-function #'xref-show-definitions-completing-read)
  (xref-show-xrefs-function #'xref-show-definitions-completing-read))

;; Code styles
(use-package editorconfig
  :hook after-init)

;; Reformat buffer stably
(use-package apheleia
  :hook (after-init . apheleia-global-mode))

;; ---------------------------------------------------------------------------
;; Miscellaneous Programming Modes
;; ---------------------------------------------------------------------------
(use-package cask-mode)
(use-package cmake-mode)
(use-package csv-mode)
(use-package lua-mode)

(use-package powershell
  :custom (explicit-pwsh.exe-args explicit-powershell.exe-args))

(if (chamomile-treesit-available-p)
    (use-package yaml-ts-mode)
  (use-package yaml-mode))

;; Protobuf item configuration
(use-package protobuf-mode
  :hook (protobuf-mode
         .
         (lambda ()
           "Set up Protobuf's imenu generic expressions."
           (setq imenu-generic-expression
                 '((nil "^[[:space:]]*\\(message\\|service\\|enum\\)\
[[:space:]]+\\([[:alnum:]]+\\)" 2))))))

;; nXML item for special file types
(use-package nxml-mode
  :ensure nil
  :mode ("\\.xaml\\'"))

(provide 'init-prog)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-prog.el ends here
