;;; init-package.el --- Initialize package configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Initialize package archives, user settings and use-package defaults.

;;; Code:

(eval-when-compile
  (require 'init-const)
  (require 'init-custom))

;; Suppress warnings
(defvar use-package-always-ensure)
(defvar use-package-always-defer)
(defvar use-package-expand-minimally)
(defvar use-package-enable-imenu-support)

(declare-function set-package-archives "init-funcs")
(declare-function chamomile-test-package-archives "init-funcs")

;; At first startup
(when (and (not (file-exists-p custom-file))
           (file-exists-p chamomile-custom-example-file))
  ;; Copy template
  (copy-file chamomile-custom-example-file custom-file)

  ;; Test and select the fastest package archives
  (message "Testing connection... Please wait a moment.")
  (set-package-archives (chamomile-test-package-archives 'nochart)))

;; Load `custom-file'
(load custom-file 'noerror)

;; HACK: DO NOT save `package-selected-packages' to `custom-file'
;; @see https://github.com/jwiegley/use-package/issues/383#issuecomment-247801751
(with-no-warnings
  (defun my/package--save-selected-packages (&optional value)
    "Set `package-selected-packages' to VALUE but don't save to custom.el."
    (when (or value after-init-time)
      ;; It is valid to set it to nil, for example when the last package
      ;; is uninstalled.  But it shouldn't be done at init time, to
      ;; avoid overwriting configurations that haven't yet been loaded.
      (setq package-selected-packages (sort value #'string<)))
    (unless after-init-time
      (add-hook 'after-init-hook #'my/package--save-selected-packages)))
  (advice-add #'package--save-selected-packages :override #'my/package--save-selected-packages))

;; Set ELPA packages
(set-package-archives chamomile-package-archives nil nil t)

;; Initialize packages
(unless (bound-and-true-p package--initialized) ; To avoid warnings in 27
  (setq package-enable-at-startup nil)          ; To prevent initializing twice
  (package-initialize))

;; Prettify package list
(set-face-attribute 'package-status-available nil :inherit 'font-lock-string-face)
(set-face-attribute 'package-description nil :inherit 'font-lock-comment-face)

;; Setup `use-package'
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

;; Should set before loading `use-package'
(setq use-package-always-ensure t
      use-package-always-defer t
      use-package-expand-minimally t
      use-package-enable-imenu-support t)

;; HACK: In 31+, the keyword ":custom-face" is incompatible with `doom-themes'
;; @see https://github.com/doomemacs/themes/issues/893
(with-no-warnings
  (when emacs/>=31p
    (defun my/use-package-handler/:custom-face (name _keyword args rest state)
      "Generate use-package custom-face keyword code."
      (use-package-concat
       (mapcar #'(lambda (def)
                   `(progn
                      (apply #'face-spec-set (append (backquote ,def)))
                      (put ',(car def) 'face-modified t)))
               args)
       (use-package-process-keywords name rest state)))
    (advice-add #'use-package-handler/:custom-face :override #'my/use-package-handler/:custom-face)))

;; Update GPG keyring for GNU ELPA
(use-package gnu-elpa-keyring-update)

;; Update packages
(unless (fboundp 'package-upgrade-all)
  (use-package auto-package-update
    :autoload auto-package-update-now
    :custom
    (auto-package-update-delete-old-versions t)
    (auto-package-update-hide-results t)
    :init (defalias 'package-upgrade-all #'auto-package-update-now)))

(provide 'init-package)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-package.el ends here
