;;; early-init.el --- Early initialization. -*- lexical-binding: t no-byte-compile: t -*-

;;; Commentary:
;; Configure startup optimizations before package and frame initialization.

;;; Code:

;; Redirect runtime data files into .cache/
(let ((cache-dir (locate-user-emacs-file ".cache/")))
  (setq auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" cache-dir)
        tramp-persistency-file-name (expand-file-name "tramp" cache-dir))
  (when (fboundp 'startup-redirect-eln-cache)
    (startup-redirect-eln-cache (expand-file-name "eln-cache" cache-dir))))

;; PERF: Defer garbage collection further back in the startup process.
;; `gcmh-mode' (in init-base.el) will restore this after startup.
(setq gc-cons-percentage 1.0)
(if noninteractive  ; in CLI sessions
    (setq gc-cons-threshold #x8000000)  ; 128MB
  (setq gc-cons-threshold most-positive-fixnum))

;; Increase how much is read from processes in a single chunk (default is 4kb)
(setq read-process-output-max #x10000)  ; 64kb

;; PERF: Many elisp file API calls consult `file-name-handler-alist'.
;; Setting it to nil speeds up startup significantly.
;; Reduce file-name operations on `load-path'. No dynamic modules are
;; loaded this early, so we skip .so/.dll search. Also skip .gz to
;; avoid decompression checks.
;; We restore them after startup.
(let ((default-file-name-handler-alist file-name-handler-alist)
      (default-load-suffixes load-suffixes)
      (default-load-file-rep-suffixes load-file-rep-suffixes))
  (setq file-name-handler-alist nil
        load-suffixes '(".elc" ".el")
        load-file-rep-suffixes '(""))
  (add-hook 'emacs-startup-hook
            (lambda ()
              (setq load-suffixes default-load-suffixes
                    load-file-rep-suffixes default-load-file-rep-suffixes
                    file-name-handler-alist default-file-name-handler-alist))
            101))

;; PERF: introduced in Emacs 31 to speed up startup ~15%
(when (boundp 'load-path-filter-function)
  (setq load-path-filter-function #'load-path-filter-cache-directory-files))

;; Prevent unwanted runtime compilation for gccemacs (native-comp) users;
;; packages are compiled ahead-of-time when they are installed and site files
;; are compiled when gccemacs is installed.
(setq native-comp-deferred-compilation nil ;; obsolete since 29.1
      native-comp-jit-compilation nil)

;; PERF: reduce the startup time
(setq package-quickstart t)

;; Package initialize occurs automatically, before `user-init-file' is
;; loaded, but after `early-init-file'. We handle package
;; initialization, so we must prevent Emacs from doing it early!
(setq package-enable-at-startup nil)

;; In noninteractive sessions, prioritize non-byte-compiled source files to
;; prevent the use of stale byte-code. Otherwise, it saves us a little IO time
;; to skip the mtime checks on every *.elc file.
(setq load-prefer-newer noninteractive)

;; Explicitly set the preferred coding systems to avoid annoying prompt
;; from emacs (especially on Microsoft Windows)
(prefer-coding-system 'utf-8)

;; `use-package' is builtin since 29.
;; It must be set before loading `use-package'.
(setq use-package-enable-imenu-support t)

;; Inhibit resizing frame
(setq frame-inhibit-implied-resize t)

;; Faster to disable these here (before they've been initialized)
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Prevent flash of unstyled mode line
(setq-default mode-line-format nil)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; early-init.el ends here
