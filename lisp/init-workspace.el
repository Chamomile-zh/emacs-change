;;; init-workspace.el --- Initialize workspace configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure project workspaces and manually saved window layouts.

;;; Code:

(eval-when-compile
  (require 'init-custom))

(use-package project-x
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
