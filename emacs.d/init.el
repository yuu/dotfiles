;;; -*- lexical-binding: t; -*-
;;; package --- Summary
;;; Commentary:
;;; Code:

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 5))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/raxod502/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)

(setq debug-on-error nil)
(setq straight-vc-git-debug nil)

(use-package straight
  :straight nil
  :custom (straight-use-package-by-default t))

(use-package init-loader
  :custom
  (init-loader-show-log-after-init nil)
  :config
  (init-loader-load (concat user-emacs-directory "inits")))

;;; init.el ends here

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(safe-local-variable-values
    '((eglot-server-programs
        (((js-ts-mode :language-id "javascript")
           (tsx-ts-mode :language-id "typescriptreact")
           (typescript-ts-mode :language-id "typescript"))
          "rass" "--" "node_modules/.bin/typescript-language-server"
          "--stdio"))
       (eglot-server-programs
         (((js-ts-mode :language-id "javascript")
            (tsx-ts-mode :language-id "typescriptreact")
            (typescript-ts-mode :language-id "typescript"))
           "rass" "--" "node_modules/.bin/tsserver" "--stdio"))
       (eglot-server-programs
         (((js-ts-mode :language-id "javascript")
            (tsx-ts-mode :language-id "typescriptreact")
            (typescript-ts-mode :language-id "typescript"))
           "rass" "--" "node_modules/.bin/typescript-language-server"
           "--stdio" "--" "node_modules/.bin/oxlint" "--lsp"))
       (eglot-server-programs
         (((js-ts-mode :language-id "javascript")
            (tsx-ts-mode :language-id "typescriptreact")
            (typescript-ts-mode :language-id "typescript"))
           "rass" "--" "node_modules/.bin/tsc" "--lsp" "--stdio" "--"
           "node_modules/.bin/oxlint" "--lsp")))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
