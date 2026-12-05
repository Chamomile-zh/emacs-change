;; init-markdown.el --- Initialize minimal Markdown configurations. -*- lexical-binding: t -*-

;;; Commentary:
;; Minimal Markdown editing with modern table rendering.

;;; Code:

(eval-when-compile
  (require 'init-const))

(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode))
  :init
  (setq markdown-enable-wiki-links t
        markdown-italic-underscore t
        markdown-asymmetric-header t
        markdown-make-gfm-checkboxes-buttons t
        markdown-gfm-uppercase-checkbox t
        markdown-fontify-code-blocks-natively t)
  :config
  (with-no-warnings
    ;; Use `which-key' instead
    (advice-add #'markdown--command-map-prompt :override #'ignore)
    (advice-add #'markdown--style-map-prompt   :override #'ignore)))

(when (and emacs/>=31p
           (chamomile-treesit-available-p))
  ;; Built into Emacs 31+ (负责美化表格线与现代样式渲染)
  (use-package markdown-ts-mode
    :ensure nil
    :functions chamomile-treesit-available-p
    :mode ("\\.md\\'" "\\.mdx\\'" "\\.markdown\\'")
    :custom (markdown-ts-ellipsis " ⌄")
    :config (require 'markdown-ts-mode-x))

  ;; 光标移开时保持表格美化渲染，光标进入表格时自动展开原始符号方便编辑
  (use-package markdown-ts-appear
    :custom (markdown-ts-appear-table-reveal 'table)
    :hook (markdown-ts-mode . markdown-ts-appear-mode)))

(provide 'init-markdown)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; init-markdown.el ends here
