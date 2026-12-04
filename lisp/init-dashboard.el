;; init-dashboard.el --- Initialize dashboard configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure the startup dashboard and saved-session restoration.

;;; Code:

(eval-when-compile
  (require 'init-custom))

;; Dashboard
(use-package dashboard
  :autoload dashboard-setup-startup-hook
  :functions icons-displayable-p nerd-icons-octicon
  :custom-face
  (dashboard-heading ((t (:inherit (font-lock-string-face bold)))))
  (dashboard-items-face ((t (:weight normal))))
  (dashboard-no-items-face ((t (:weight normal))))
  :bind (("<f2>" . open-dashboard)
         :map dashboard-mode-map
         ("s" . dashboard-jump-to-restore)
         ("q" . quit-dashboard))
  :hook (dashboard-mode . (lambda ()
                            (setq-local frame-title-format nil
                                        global-hl-line-mode nil)))
  :init
  (setq dashboard-banner-logo-title "Welcome back, Chamomile!"
        dashboard-startup-banner (or chamomile-logo 'official)
        dashboard-image-banner-max-height 250
        dashboard-image-banner-max-width 500
        dashboard-page-separator "\n\n"
        dashboard-projects-backend 'project-el
        dashboard-path-style 'truncate-middle
        dashboard-path-max-length 60
        dashboard-center-content t
        dashboard-vertically-center-content t
        dashboard-show-shortcuts nil
        dashboard-items '((recents . 8)
                          (restore . 10)
                          (projects . 5)
                          (bookmarks . 5))

        dashboard-startupify-list '(dashboard-insert-banner
                                    dashboard-insert-newline
                                    dashboard-insert-banner-title
                                    dashboard-insert-newline
                                    dashboard-insert-items
                                    dashboard-insert-newline
                                    dashboard-insert-footer)

        dashboard-display-icons-p #'icons-displayable-p
        dashboard-set-file-icons chamomile-icon
        dashboard-set-heading-icons chamomile-icon
        dashboard-heading-icons '((recents   . "nf-oct-history")
                                  (bookmarks . "nf-oct-bookmark")
                                  (agenda    . "nf-oct-calendar")
                                  (projects  . "nf-oct-briefcase")
                                  (registers . "nf-oct-database"))

        dashboard-navigator-buttons nil
        dashboard-footer-messages '("就算是开玩笑也请不要这样说")

        dashboard-footer-icon
        (if (icons-displayable-p)
            (nerd-icons-octicon "nf-oct-heart" :height 1.2 :face 'nerd-icons-lred)
          (propertize ">" 'face 'dashboard-footer)))

  (and chamomile-dashboard (dashboard-setup-startup-hook))
  :config
  (with-no-warnings
    (defvar-local chamomile-dashboard--sessions nil
      "Saved sessions corresponding to the current Restore section.")
    ;; Dashboard initializes its major mode after inserting the sections.
    (put 'chamomile-dashboard--sessions 'permanent-local t)

    (defun chamomile-dashboard--saved-sessions ()
      "Return saved project/layout records without changing session data."
      (when (require 'project-x nil t)
        (project-x--ensure-window-state-loaded)
        (let (sessions)
          (dolist (record project-x-window-alist)
            ;; The alist also contains metadata such as *last-active-project*.
            (when (stringp (car record))
              (let* ((root (file-name-as-directory (expand-file-name (car record))))
                     (entry (project-x--migrate-entry (cdr record)))
                     (label (or (alist-get 'label entry)
                                (file-name-nondirectory (directory-file-name root)))))
                (dolist (layout (alist-get 'layouts entry))
                  (when (and (alist-get 'windows (cdr layout))
                             (or (alist-get 'buffers (cdr layout))
                                 (alist-get 'files (cdr layout))))
                    (push (list :root root :label label :layout (car layout))
                          sessions))))))
          (nreverse sessions))))

    (defun chamomile-dashboard-restore-session (root layout)
      "Restore the saved LAYOUT of project ROOT in its project tab."
      (require 'project-x)
      (unless (file-directory-p root)
        (user-error "Project directory no longer exists: %s" root))
      (let* ((entry (project-x--session-entry root))
             (data (project-x--entry-layout-data entry layout)))
        (unless (and (alist-get 'windows data)
                     (or (alist-get 'buffers data) (alist-get 'files data)))
          (user-error "Saved session no longer exists; refresh Dashboard")))
      (when (derived-mode-p 'dashboard-mode)
        (quit-dashboard))
      (let ((default-directory root))
        (when (bound-and-true-p project-x-tabs-mode)
          (project-x--tab-select-or-create root))
        (pcase (project-x--window-state-restore root layout)
          ('restored (message "Restored %s / %s" root layout))
          ('stale (dired root)
                  (message "Session files no longer exist; opened project directory"))
          (_ (user-error "Could not restore %s / %s" root layout)))))

    (defun chamomile-dashboard-insert-sessions (list-size)
      "Insert up to LIST-SIZE saved project sessions as a Restore section."
      (let ((start (point)))
        (setq chamomile-dashboard--sessions
              (dashboard-subseq (chamomile-dashboard--saved-sessions) list-size))
        (dashboard-insert-heading
         "Restore:"
         (when dashboard-show-shortcuts (dashboard-get-shortcut 'restore))
         (when (and dashboard-set-heading-icons (dashboard-display-icons-p))
           (dashboard-heading-icon 'restore)))
        (if chamomile-dashboard--sessions
            (dolist (session chamomile-dashboard--sessions)
              (let ((root (plist-get session :root))
                    (layout (plist-get session :layout)))
                (insert "\n    ")
                (widget-create
                 'item
                 :tag (propertize
                       (format "%s / %s  —  %s"
                               (plist-get session :label) layout
                               (abbreviate-file-name root))
                       'dashboard-path root)
                 :chamomile-dashboard-session session
                 :help-echo (format "Restore saved layout %s" layout)
                 :action (lambda (&rest _)
                           (chamomile-dashboard-restore-session root layout))
                 :button-face 'dashboard-items-face
                 :mouse-face 'highlight
                 :button-prefix "" :button-suffix "" :format "%[%t%]")))
          (insert (propertize "\n    --- No saved sessions ---"
                              'face 'dashboard-no-items-face)))
        ;; Teach Dashboard's section navigation about this custom section.
        ;; Do not let following sections inherit the marker.
        (add-text-properties
         start (point)
         '(chamomile-dashboard-section restore
                                     rear-nonsticky (chamomile-dashboard-section)))))

    (defun dashboard-jump-to-restore ()
      "Jump to the first entry of the Restore section."
      (interactive)
      (let ((start (text-property-any (point-min) (point-max)
                                      'chamomile-dashboard-section 'restore)))
        (unless start (user-error "No Restore section in this buffer"))
        (goto-char start)
        (forward-line 1)
        (back-to-indentation)))

    (defun chamomile-dashboard--current-section (original)
      "Recognize Restore, otherwise delegate to ORIGINAL."
      (or (get-text-property (point) 'chamomile-dashboard-section)
          (funcall original)))

    (defun chamomile-dashboard--section-list (original section)
      "Return Restore paths, or ask ORIGINAL about SECTION."
      (if (eq section 'restore)
          (mapcar (lambda (session) (plist-get session :root))
                  chamomile-dashboard--sessions)
        (funcall original section)))

    (defun chamomile-dashboard--protect-sessions (original &rest args)
      "Do not auto-save a Dashboard window over a project's code layout."
      (unless (get-buffer-window dashboard-buffer-name (selected-frame))
        (apply original args)))

    (setf (alist-get 'restore dashboard-item-generators)
          #'chamomile-dashboard-insert-sessions
          (alist-get 'restore dashboard-item-shortcuts) "s"
          (alist-get 'restore dashboard-heading-icons) "nf-oct-history")
    (advice-add 'dashboard--current-section :around #'chamomile-dashboard--current-section)
    (advice-add 'dashboard--section-list :around #'chamomile-dashboard--section-list)
    (with-eval-after-load 'project-x
      (advice-add 'project-x--auto-save-current :around
                  #'chamomile-dashboard--protect-sessions))
    ;; Remove obsolete navigator bindings when this file is reloaded, too.
    (dolist (key '("H" "O" "S" "U"))
      (define-key dashboard-mode-map (kbd key) nil))

    (defun restore-session ()
      "Restore the previous session."
      (interactive)
      (quit-dashboard)
      (project-x-restore-last-project))

    (defun open-setting-files ()
      "Open setting files."
      (interactive)
      (quit-dashboard)
      (find-custom-file))

    (defvar dashboard-recover-layout-p nil)
    (defun open-dashboard ()
      "Display dashboard in maximized window."
      (interactive)
      ;; Check if need to recover layout
      (when (length> (window-list-1)
                     ;; exclude `treemacs' window
                     (if (and (fboundp 'treemacs-current-visibility)
                              (eq (treemacs-current-visibility) 'visible))
                         2
                       1))
        (setq dashboard-recover-layout-p t)
        (delete-other-windows))
      (dashboard-open))

    (defun quit-dashboard ()
      "Quit dashboard."
      (interactive)
      (quit-window t)
      ;; Recover layout
      (when dashboard-recover-layout-p
        (and (bound-and-true-p winner-mode) (winner-undo))
        (setq dashboard-recover-layout-p nil)))))

(provide 'init-dashboard)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-dashboard.el ends here
