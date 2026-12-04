;; init-check.el --- Initialize check configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure Flymake diagnostics and their display.

;;; Code:

(use-package flymake
  :functions my/elisp-flymake-byte-compile
  :bind ("C-c f" . flymake-show-buffer-diagnostics)
  :hook prog-mode
  :custom
  ;; Avoid re-running checks on every short idle while typing.
  (flymake-no-changes-timeout nil)
  ;; layout diagnostic information below the affected line with Unicode graphics.
  (flymake-inline-diagnostics 'fancy)
  (flymake-fringe-indicator-position 'right-fringe)
  (flymake-margin-indicator-position 'right-margin)
  :config
  ;; Check elisp with `load-path'
  (defun my/elisp-flymake-byte-compile (fn &rest args)
    "Advice function to make Flymake inherit `load-path' and packages."
    (let ((elisp-flymake-byte-compile-load-path
           (append elisp-flymake-byte-compile-load-path load-path)))
      (apply fn args)))
  (advice-add 'elisp-flymake-byte-compile :around #'my/elisp-flymake-byte-compile)

  ;; Display Flymake errors with overlays
  (unless (boundp 'flymake-inline-diagnostics)
    (use-package flyover
      :functions chamomile-dark-theme-p
      :custom
      (flyover-checkers '(flymake))
      (flyover-background-lightness (if (chamomile-dark-theme-p) 35 75))
      (flyover-icon-background-tint-percent 50)
      :hook flymake-mode)))

(provide 'init-check)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-check.el ends here
