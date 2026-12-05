;;; init-workspace.el --- Initialize workspace configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure project workspaces and manually saved window layouts.

;;; Code:

(eval-when-compile
  (require 'init-custom))

(use-package project
  :ensure nil
  :init
  (setq project-list-file
        (expand-file-name "project/projects.eld" chamomile-cache-dir))
  (make-directory (file-name-directory project-list-file) t))

(use-package project-x
  :init
  (setq project-x-window-list-file
        (expand-file-name "project-x/project-window-list" chamomile-cache-dir))
  (make-directory (file-name-directory project-x-window-list-file) t)
  :custom
  ;; Save project layouts manually; never schedule idle auto-saves.
  (project-x-auto-save-delay nil)
  ;; use the custom prompter that shows session labels
  (project-prompter #'project-x--project-prompt)
  ;; automatically restore the last project on startup
  (project-x-restore-last-project-on-startup (not chamomile-dashboard))
  ;; not display tab bar
  (tab-bar-show nil)
  :hook
  (after-init     . project-x-mode)
  (project-x-mode . project-x-tabs-mode)
  :config
  ;; Also stop a pending save when this configuration is reloaded.
  (when (timerp project-x--auto-save-timer)
    (cancel-timer project-x--auto-save-timer))
  (setq project-x--auto-save-timer nil))

(provide 'init-workspace)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-workspace.el ends here
