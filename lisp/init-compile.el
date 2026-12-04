;; init-compile.el --- Project-aware compilation. -*- lexical-binding: t -*-

;;; Commentary:
;; Infer commands for interactive `compile' and reuse the last compilation
;; from source buffers, without changing programmatic compilation calls.

;;; Code:

(require 'compile)
(require 'project)
(require 'seq)

(defun my/compile--directory-command (directory)
  "Return a build command for DIRECTORY, or nil if none is recognized."
  (cond
   ((file-exists-p (expand-file-name "CMakeCache.txt" directory))
    "cmake --build .")
   ((file-exists-p (expand-file-name "CMakeLists.txt" directory))
    (if (file-exists-p (expand-file-name "build/CMakeCache.txt" directory))
        "cmake --build build"
      "cmake -S . -B build && cmake --build build"))
   ((seq-some (lambda (name)
                (file-exists-p (expand-file-name name directory)))
              '("GNUmakefile" "makefile" "Makefile"))
    "make -k")
   ((file-exists-p (expand-file-name "Cargo.toml" directory))
    "cargo build")
   ((file-exists-p (expand-file-name "go.mod" directory))
    "go run .")))

(defun my/compile--single-file-command ()
  "Return a C/C++ single-file compile command, or nil."
  (when buffer-file-name
    (let* ((extension (file-name-extension buffer-file-name))
           (compiler (cond ((equal extension "c") "gcc")
                           ((member extension '("cc" "cpp" "cxx" "c++" "C"))
                            "g++"))))
      (when compiler
        (format "mkdir -p build && %s -Wall -Wextra -g %s -o %s"
                compiler
                (shell-quote-argument buffer-file-name)
                (shell-quote-argument
                 (concat "build/"
                         (file-name-base buffer-file-name))))))))

(defun my/compile--context ()
  "Return (DIRECTORY . COMMAND) for the current buffer.
Prefer an explicit buffer-local `compile-command', then the nearest build
marker at or below the project root, then a standalone C/C++ file.
Directories without a project are searched upward to the filesystem root."
  (let ((start (file-name-as-directory
                (expand-file-name
                 (if buffer-file-name
                     (file-name-directory buffer-file-name)
                   default-directory)))))
    (if (local-variable-p 'compile-command)
        (cons default-directory (eval compile-command t))
      (let* ((project (project-current nil start))
             (root (and project
                        (file-name-as-directory
                         (expand-file-name (project-root project)))))
             (directory start)
             context)
        ;; Do not let an unrelated active workspace determine the boundary.
        (unless (and root
                     (or (equal start root)
                         (file-in-directory-p start root)))
          (setq root nil))
        (while (and directory (not context))
          (if-let* ((command (my/compile--directory-command directory)))
              (setq context (cons directory command))
            (let ((parent (file-name-directory
                           (directory-file-name directory))))
              (setq directory
                    (unless (or (equal directory root)
                                (equal directory parent))
                      parent)))))
        (or context
            (when-let* ((command (my/compile--single-file-command)))
              (cons start command))
            (cons default-directory (eval compile-command t)))))))

(defun my/compile--interactive-args ()
  "Read `compile' arguments using the detected command and directory."
  (let* ((context (my/compile--context))
         (default-directory (car context))
         (command (cdr context)))
    (list (if (or compilation-read-command current-prefix-arg)
              (compilation-read-command command)
            command)
          (consp current-prefix-arg))))

(defun my/compile--around (original command &optional comint)
  "Run interactive ORIGINAL with COMMAND in the detected project directory.
Pass programmatic calls, including COMINT, through unchanged."
  (interactive (my/compile--interactive-args))
  (if (called-interactively-p 'interactive)
      (let* ((context (my/compile--context))
             (default-directory (car context))
             ;; Keep the detected default from overwriting a global command.
             (compile-command (cdr context)))
        (funcall original command comint))
    (funcall original command comint)))

(advice-add 'compile :around #'my/compile--around)

(defun my/recompile-in-last-buffer (original &optional edit-command)
  "Call ORIGINAL with EDIT-COMMAND in the last compilation buffer.
Keep the current buffer when it already has compilation arguments, and
preserve the built-in fallback when no live compilation buffer exists."
  (if (or compilation-arguments
          (not (buffer-live-p compilation-last-buffer)))
      (funcall original edit-command)
    (with-current-buffer compilation-last-buffer
      (funcall original edit-command))))

(advice-add 'recompile :around #'my/recompile-in-last-buffer)

(provide 'init-compile)
;;; init-compile.el ends here
