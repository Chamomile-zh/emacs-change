;; init-go.el --- Initialize Golang configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure Go Tree-sitter modes and manually install missing Go tools.

;;; Code:

(eval-when-compile
  (require 'init-custom))
(require 'init-funcs)
(require 'compile)

;; Match this machine's GOBIN.  Append it so system tools retain priority.
(let ((bin (expand-file-name "~/.local/share/go/bin")))
  (add-to-list 'exec-path bin t)
  (unless (member bin (split-string (or (getenv "PATH") "")
                                    path-separator t))
    (setenv "PATH"
            (mapconcat #'identity
                       (append (split-string (or (getenv "PATH") "")
                                             path-separator t)
                               (list bin))
                       path-separator))))

(defvar go-tools
  '(("gopls"        . "golang.org/x/tools/gopls")
    ("goimports"    . "golang.org/x/tools/cmd/goimports")
    ("staticcheck"  . "honnef.co/go/tools/cmd/staticcheck")
    ("dlv"          . "github.com/go-delve/delve/cmd/dlv")
    ("gogetdoc"     . "github.com/zmb3/gogetdoc")
    ("impl"         . "github.com/josharian/impl")
    ("gotests"      . "github.com/cweill/gotests/...")
    ("gomodifytags" . "github.com/fatih/gomodifytags")
    ("fillstruct"   . "github.com/davidrjenni/reftools/cmd/fillstruct"))
  "Go executable names and their installation packages.
Existing executables, including tools installed with pacman, are reused.")

(defun go-install-tools ()
  "Install missing Go tools without updating existing executables.
Run installations sequentially in a compilation buffer, stopping on error.
This command is manual: opening a Go file never starts tool installation."
  (interactive)
  (unless (executable-find "go")
    (user-error "Cannot find go in exec-path"))
  (let (commands)
    (dolist (tool go-tools)
      (unless (executable-find (car tool))
        (push (format "go install %s"
                      (shell-quote-argument (concat (cdr tool) "@latest")))
              commands)))
    (if commands
        (compile (mapconcat #'identity (nreverse commands) " && "))
      (message "All Go tools are available; nothing to install"))))

(defun chamomile-go--compile (command)
  "Run COMMAND at the current Go module root, or in the current directory."
  (unless (executable-find "go")
    (user-error "Cannot find go in exec-path"))
  (let* ((directory (if buffer-file-name
                        (file-name-directory buffer-file-name)
                      default-directory))
         (default-directory (or (locate-dominating-file directory "go.mod")
                                directory)))
    (compile command)))

(defun chamomile-go-test-project ()
  "Run all tests in the current Go module."
  (interactive)
  (chamomile-go--compile "go test ./..."))

(defun chamomile-go-run-project ()
  "Run the package at the current Go module root."
  (interactive)
  (chamomile-go--compile "go run ."))

(when (chamomile-treesit-available-p)
  (use-package go-ts-mode
    :ensure nil
    :functions exec-path-from-shell-copy-envs
    :mode (("\\.go\\'" . go-ts-mode)
           ("/go\\.mod\\'" . go-mod-ts-mode)
           ("/go\\.work\\'" . go-work-ts-mode))
    :bind (:map go-ts-mode-map
           ("C-c t j" . chamomile-go-test-project)
           ("C-c t x" . chamomile-go-run-project))
    :custom (go-ts-mode-indent-offset 4)
    :init
    ;; Redirect any remaining autoloads from old packages to the built-in modes.
    (dolist (entry '((go-mode . go-ts-mode)
                     (go-dot-mod-mode . go-mod-ts-mode)
                     (go-dot-work-mode . go-work-ts-mode)))
      (setf (alist-get (car entry) major-mode-remap-alist) (cdr entry)))
    ;; Org appends "-mode" to the language-mode name.
    (with-eval-after-load 'org-src
      (setf (alist-get "go" org-src-lang-modes nil nil #'equal) 'go-ts))
    :config
    (with-eval-after-load 'exec-path-from-shell
      (exec-path-from-shell-copy-envs '("GOPATH" "GO111MODULE" "GOPROXY")))))

(provide 'init-go)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-go.el ends here
