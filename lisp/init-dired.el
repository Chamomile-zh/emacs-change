;; init-dired.el --- Initialize dired configurations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Configure Dired file management, sorting and display.

;;; Code:

;; Directory operations
(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
         ("C-c C-p" . wdired-change-to-wdired-mode))
  :config
  ;; Guess a default target directory
  (setq dired-dwim-target t)

  ;; Show directory first
  (setq dired-listing-switches "-alh --group-directories-first"))

;; Quick sort dired buffers
(use-package dired-quick-sort
  :after dired
  :bind (:map dired-mode-map
         ("S" . dired-quick-sort-transient))
  :hook (dired-mode . dired-quick-sort-set-switches))

;; Hide gitignored files
(use-package dired-gitignore
  :after dired
  :bind (:map dired-mode-map
         (")" . dired-gitignore-mode)))

;; Allow rsync from dired buffers
(use-package dired-rsync
  :after dired
  :bind (:map dired-mode-map
         ("C-c C-r" . dired-rsync)))

;; Colorful dired
(use-package diredfl
  :hook dired-mode)

;; Shows icons in dired
(use-package nerd-icons-dired
  :functions (nerd-icons-icon-for-dir my/nerd-icons-icon-for-dir)
  :hook dired-mode
  :init
  (defface nerd-icons-dired-dir-face
    '((t nil))
    "Face for the directory icon."
    :group 'nerd-icons-faces)
  (defun my/nerd-icons-icon-for-dir (dir &rest args)
    (apply #'nerd-icons-icon-for-dir
           dir
           :face 'nerd-icons-dired-dir-face
           args))
  (setq nerd-icons-dired-dir-icon-function #'my/nerd-icons-icon-for-dir))

;; Extra Dired functionality
(use-package dired-aux :ensure nil)
(use-package dired-x
  :ensure nil
  :init
  (let ((cmd "xdg-open"))
    (setq dired-guess-shell-alist-user
          `(("\\.pdf\\'" ,cmd)
            ("\\.docx\\'" ,cmd)
            ("\\.\\(?:djvu\\|eps\\)\\'" ,cmd)
            ("\\.\\(?:jpg\\|jpeg\\|png\\|gif\\|xpm\\)\\'" ,cmd)
            ("\\.\\(?:xcf\\)\\'" ,cmd)
            ("\\.csv\\'" ,cmd)
            ("\\.tex\\'" ,cmd)
            ("\\.\\(?:mp4\\|mkv\\|avi\\|flv\\|rm\\|rmvb\\|ogv\\)\\(?:\\.part\\)?\\'" ,cmd)
            ("\\.\\(?:mp3\\|flac\\)\\'" ,cmd)
            ("\\.html?\\'" ,cmd)
            ("\\.md\\'" ,cmd))))
  :config
  (setq dired-omit-files
        (concat dired-omit-files
                "\\|^.DS_Store$\\|^.projectile$\\|^.git*\\|^.svn$\\|^.vscode$\\|\\.js\\.meta$\\|\\.meta$\\|\\.elc$\\|^.emacs.*")))

(provide 'init-dired)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-dired.el ends here
