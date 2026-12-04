;; init-custom.el --- Define customizations.	-*- lexical-binding: t -*-

;;; Commentary:
;; Define shared configuration options and their defaults.

;;; Code:

(eval-when-compile
  (require 'package))

(defgroup chamomile nil
  "Chamomile Emacs customization."
  :group 'convenience)

(defcustom chamomile-logo (locate-user-emacs-file (if (display-graphic-p) "logo.png" "banner.txt"))
  "Set Chamomile logo. nil means official logo."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-full-name user-full-name
  "Set user full name."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-mail-address user-mail-address
  "Set user email address."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-org-directory (expand-file-name "~/org")
  "Set org directory."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-proxy "127.0.0.1:7897"
  "Set HTTP/HTTPS proxy."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-socks-proxy "127.0.0.1:7897"
  "Set SOCKS proxy."
  :group 'chamomile
  :type 'string)

(defcustom chamomile-use-exec-path-from-shell
  (and (or (memq window-system '(mac ns x)) (daemonp))
       (not (bound-and-true-p ns-emacs-plus-injected-path)))
  "Use `exec-path-from-shell' or not.
If using emacs-plus with path ejection, set to nil."
  :group 'chamomile
  :type 'boolean)

(defcustom chamomile-icon t
  "Display icons or not."
  :group 'chamomile
  :type 'boolean)

;; Emacs Lisp Package Archive (ELPA)
(defcustom chamomile-package-archives-alist
  (let ((proto (if (gnutls-available-p) "https" "http")))
    `((melpa   . (("gnu"    . ,(format "%s://elpa.gnu.org/packages/" proto))
                  ("nongnu" . ,(format "%s://elpa.nongnu.org/nongnu/" proto))
                  ("melpa"  . ,(format "%s://melpa.org/packages/" proto))))
      (bfsu    . (("gnu"    . ,(format "%s://mirrors.bfsu.edu.cn/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.bfsu.edu.cn/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.bfsu.edu.cn/elpa/melpa/" proto))))
      (cernet  . (("gnu"    . ,(format "%s://mirrors.cernet.edu.cn/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.cernet.edu.cn/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.cernet.edu.cn/elpa/melpa/" proto))))
      (iscas   . (("gnu"    . ,(format "%s://mirror.iscas.ac.cn/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirror.iscas.ac.cn/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirror.iscas.ac.cn/elpa/melpa/" proto))))
      (netease . (("gnu"    . ,(format "%s://mirrors.163.com/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.163.com/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.163.com/elpa/melpa/" proto))))
      (sjtu    . (("gnu"    . ,(format "%s://mirrors.sjtug.sjtu.edu.cn/emacs-elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.sjtug.sjtu.edu.cn/emacs-elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.sjtug.sjtu.edu.cn/emacs-elpa/melpa/" proto))))
      (tuna    . (("gnu"    . ,(format "%s://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.tuna.tsinghua.edu.cn/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/" proto))))
      (ustc    . (("gnu"    . ,(format "%s://mirrors.ustc.edu.cn/elpa/gnu/" proto))
                  ("nongnu" . ,(format "%s://mirrors.ustc.edu.cn/elpa/nongnu/" proto))
                  ("melpa"  . ,(format "%s://mirrors.ustc.edu.cn/elpa/melpa/" proto))))))
  "A list of the package archives."
  :group 'chamomile
  :type '(alist :key-type (symbol :tag "Archive group name")
                :value-type (alist :key-type (string :tag "Archive name")
                                   :value-type (string :tag "URL or directory name"))))

(defcustom chamomile-package-archives 'melpa
  "Set package archives from which to fetch."
  :group 'chamomile
  :set (lambda (symbol value)
         (set symbol value)
         (setq package-archives
               (or (alist-get value chamomile-package-archives-alist)
                   (error "Unknown package archives: `%s'" value))))
  :type `(choice ,@(mapcar
                    (lambda (item)
                      (let ((name (car item)))
                        (list 'const
                              :tag (capitalize (symbol-name name))
                              name)))
                    chamomile-package-archives-alist)))

(defcustom chamomile-theme-alist
  '((default . doom-one)
    (pro     . doom-monokai-pro)
    (dark    . doom-vibrant)
    (light   . doom-one-light)
    (warm    . doom-solarized-light)
    (cold    . doom-palenight)
    (day     . doom-tomorrow-day)
    (night   . doom-tomorrow-night))
  "List of themes mapped to internal themes."
  :group 'chamomile
  :type '(alist :key-type (symbol :tag "Theme")
                :value-type (symbol :tag "Internal theme")))

(defcustom chamomile-auto-themes '(("8:00"  . doom-one-light)
				                 ("19:00" . doom-one))
  "List of themes mapped to the time they should be loaded.

The keywords `:sunrise' and `:sunset' can be used for the time
if the option `calendar-latitude' and option `calendar-longitude' are set.
For example:
  \\='((:sunrise . doom-one-light)
    (:sunset  . doom-one))"
  :group 'chamomile
  :type '(alist :key-type (string :tag "Time")
                :value-type (symbol :tag "Theme")))

(defcustom chamomile-system-themes '((dark  . doom-one)
                                   (light . doom-one-light))
  "List of themes related the system appearance.

It's only available on macOS currently."
  :group 'chamomile
  :type '(alist :key-type (symbol :tag "Appearance")
                :value-type (symbol :tag "Theme")))

(defcustom chamomile-theme 'default
  "The color theme."
  :group 'chamomile
  :type `(choice (const :tag "Auto" auto)
                 (const :tag "Random" random)
                 (const :tag "System" system)
                 ,@(mapcar
                    (lambda (item)
                      (let ((name (car item)))
                        (list 'const
                              :tag (capitalize (symbol-name name))
                              name)))
                    chamomile-theme-alist)
                 symbol))

(defcustom chamomile-completion-style 'childframe
  "Completion display style."
  :group 'chamomile
  :type '(choice (const :tag "Minibuffer" minibuffer)
                 (const :tag "Child Frame" childframe)))

(defcustom chamomile-frame-maximized-on-startup nil
  "Maximize frame on startup or not."
  :group 'chamomile
  :type 'boolean)

(defcustom chamomile-dashboard (not (daemonp))
  "Display dashboard at startup or not.
If Non-nil, use dashboard, otherwise will restore previous session."
  :group 'chamomile
  :type 'boolean)

(defcustom chamomile-lsp t
  "Enable language server or not."
  :group 'chamomile
  :type 'boolean)

(defcustom chamomile-tree-sitter t
  "Enable tree-sitter or not.
Native tree-sitter is introduced in 29."
  :group 'chamomile
  :type 'boolean)

(defcustom chamomile-prettify-symbols-alist
  '(("lambda" . ?λ)
    ("<-"     . ?←)
    ("->"     . ?→)
    ("->>"    . ?↠)
    ("=>"     . ?⇒)
    ("map"    . ?↦)
    ("/="     . ?≠)
    ("!="     . ?≠)
    ("=="     . ?≡)
    ("<="     . ?≤)
    (">="     . ?≥)
    ("=<<"    . (?= (Br . Bl) ?≪))
    (">>="    . (?≫ (Br . Bl) ?=))
    ("<=<"    . ?↢)
    (">=>"    . ?↣)
    ("&&"     . ?∧)
    ("||"     . ?∨)
    ("not"    . ?¬))
  "A list of symbol prettifications.
Nil to use font supports ligatures."
  :group 'chamomile
  :type '(alist :key-type string :value-type (choice character sexp)))

;; Load `custom-file'
(setq custom-file (locate-user-emacs-file "custom.el"))

(provide 'init-custom)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-custom.el ends here
