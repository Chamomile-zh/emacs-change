;; init-const.el --- Define constants.	-*- lexical-binding: t -*-

;;; Commentary:
;; Define shared paths and Emacs version predicates.

;;; Code:

(defconst chamomile-custom-example-file
  (locate-user-emacs-file "custom-example.el")
  "Custom example file of Chamomile Emacs.")

(defconst emacs/>=29p
  (>= emacs-major-version 29)
  "Emacs is 29 or above.")

(defconst emacs/>=29.2p
  (version<= "29.2" emacs-version)
  "Emacs is 29.2 or above.")

(defconst emacs/>=31p
  (>= emacs-major-version 31)
  "Emacs is 31 or above.")

(provide 'init-const)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-const.el ends here
