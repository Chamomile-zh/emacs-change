;; init-zig.el --- Initialize Zig configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure Zig editing mode and the zls language server.

;;; Code:

;; Zig
;; `zig-mode' registers .zig/.zon files, provides `zig fmt' formatting on save
;; and the compile/run/test commands (C-c C-b / C-c C-r / C-c C-t).
;; Eglot already maps `zig-mode' to zls by default; zls must be on `exec-path'.
(use-package zig-mode
  :mode ("\\.zig\\'" . zig-mode)
  :custom
  (zig-format-on-save t)
  (zig-indent-offset 4))

(provide 'init-zig)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-zig.el ends here
