;;; init.el --- A Fancy and Fast Emacs Configuration.	-*- lexical-binding: t no-byte-compile: t -*-

;;; Commentary:
;; Load the modules of this personal Emacs configuration.

;;; Code:

(when (version< emacs-version "28.1")
  (error "This requires Emacs 28.1 and above!"))

;;
;; Speed up Startup Process
;;

;; Optimize `auto-mode-alist'
(setq auto-mode-case-fold nil)

;;
;; Configure Load Path
;;

;; Add "lisp" and "site-lisp" to the beginning of `load-path`
(defun update-load-path (&rest _)
  "Update the `load-path` to prioritize personal configurations."
  (dolist (dir '("site-lisp" "lisp"))
    (let ((site-lisp-dir (expand-file-name dir user-emacs-directory)))
      (when (file-directory-p site-lisp-dir)
        (add-to-list 'load-path site-lisp-dir)))))

;; Initialize load paths explicitly
(update-load-path)

;; Rescan site-lisp subdirectories after package initialization
(defun add-subdirs-to-load-path (&rest _)
  "Recursively add subdirectories in `site-lisp' to `load-path'.

This runs as :after advice on `package-initialize' so that any
subdirectories added to `site-lisp' during package installation are
picked up automatically. Uses `&rest _' to absorb and ignore the
arguments passed by the advised function.

Avoid placing large projects (e.g., EAF) directly in `site-lisp',
as recursive scanning slows down startup."
  (let ((default-directory (locate-user-emacs-file "site-lisp")))
    (normal-top-level-add-subdirs-to-load-path)))

(advice-add #'package-initialize :after #'add-subdirs-to-load-path)

;; Requisites
(require 'init-const)
(require 'init-custom)
(require 'init-funcs)

;; Packages
;; Without this comment Emacs25 adds (package-initialize) here
(require 'init-package)

;; Preferences
(require 'init-base)
(require 'init-hydra)

(require 'init-ui)
(require 'init-edit)
(require 'init-completion)
(require 'init-snippet)
(require 'init-check)
(require 'init-compile)

(require 'init-bookmark)
(require 'init-dashboard)
(require 'init-dired)
(require 'init-highlight)
(require 'init-ibuffer)
(require 'init-kill-ring)
(require 'init-workspace)
(require 'init-window)
(require 'init-treemacs)

(require 'init-eshell)
(require 'init-shell)

(require 'init-markdown)
(require 'init-org)
(require 'init-reader)

(require 'init-dict)
(require 'init-utils)

;; Programming
(require 'init-vc)
(require 'init-lsp)
(require 'init-dap)

(require 'init-prog)
(require 'init-elisp)
(require 'init-c)
(require 'init-go)
(require 'init-rust)
(require 'init-python)
(require 'init-web)
(require 'init-zig)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init.el ends here
