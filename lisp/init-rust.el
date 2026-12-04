;; init-rust.el --- Initialize Rust configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure Rust and RON editing modes.

;;; Code:

;; Rust
(use-package rust-mode
  :functions chamomile-treesit-available-p
  :init (setq rust-format-on-save t
              rust-mode-treesitter-derive (chamomile-treesit-available-p)))

(use-package ron-mode
  :mode ("\\.ron"))

(provide 'init-rust)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-rust.el ends here
