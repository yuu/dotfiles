;;; -*- lexical-binding: t; -*-
;;; package --- Summary
;;; Commentary:
;;; Code:

;;; 09-general-package.el
(use-package diminish)

(use-package el-patch
  :custom
  (el-patch-use-aggressive-defvar t))

(use-package outline
  :straight (:type built-in)
  :hook (emacs-lisp-mode . outline-minor-mode)
  :custom
  (outline-minor-mode-cycle t)
  (outline-minor-mode-cycle-filter 'bolp))

;;;; modeline
(use-package smart-mode-line
  :init
  (setq sml/theme 'light)
  (setq sml/no-confirm-load-theme t))

(use-package minions
  :hook (after-init . minions-mode)
  :config
  (setq minions-mode-line-lighter "[+]"))

;;;; theme
;(use-package hc-zenburn-theme
;  :config
  ;; (load-theme 'hc-zenburn t)
;)

(use-package ef-themes
  :config
  (add-hook 'ef-themes-post-load-hook 'sml/setup)
  (add-to-list 'custom-theme-load-path (expand-file-name "themes" user-emacs-directory))
  (ef-themes-load-theme 'ef-hc-zenburn))

(use-package whitespace
  :straight (:type built-in)
  :defer t
  :commands whitespace-mode
  :config
  (setq whitespace-style '(face            ; faceで可視化
                            trailing       ; 行末
                            empty          ; 先頭/末尾の空行
                            tabs           ; タブ
                            tab-mark
                            spaces
                            space-mark     ; 表示のマッピング
                            ))

  (setq whitespace-display-mappings
    '((space-mark ?\u3000 [?\u25a1])
       (tab-mark ?\t [?\u00BB ?\t] [?\\ ?\t])))
  (setq whitespace-space-regexp "\\(\u3000+\\)")
  (set-face-foreground 'whitespace-space "#7cfc00")
  (set-face-background 'whitespace-space 'nil)
  (set-face-bold 'whitespace-space t)
  (set-face-foreground 'whitespace-tab "#669125")
  (set-face-background 'whitespace-tab 'nil)
  (set-face-underline  'whitespace-tab t))

(use-package paren
  :straight (:type built-in)
  :hook
  (after-init . show-paren-mode)
  (after-init . electric-pair-mode)
  :custom
  (show-paren-delay 0)
  (show-paren-style 'parenthesis))

(use-package dired
  :straight nil
  :bind (:map dired-mode-map
          ("C-u" . dired-up-directory)
          ("J" . dired-goto-file))
  :custom
  (dired-listing-switches "-alh"))

(use-package ansi-color
  :config
  (defun my-colorize-compilation-buffer ()
    (when (eq major-mode 'compilation-mode)
      (ansi-color-apply-on-region compilation-filter-start (point-max))))
  :hook (compilation-filter . my-colorize-compilation-buffer))

(use-package cua-mode
  :straight nil
  :bind ("C-x c TAB" . cua-rectangle-mark-mode))

(use-package alert
  :custom
  (alert-notifier-command "/opt/homebrew/bin/terminal-notifier")
  (alert-default-style 'notifier))

(use-package major-mode-hydra
  :demand
  :bind
  ("M-SPC" . major-mode-hydra))

(use-package valign
  :hook ((gfm-mode org-mode) . valign-mode))

;;; 10-use-package.el
(use-package ffap)

(use-package counsel
  :diminish (ivy-mode counsel-mode)
  :hook (
          (after-init . ivy-mode)
          (after-init . counsel-mode))
  :bind
  ("M-x" . counsel-M-x)
  ("M-y" . counsel-yank-pop)
  ("C-x b" . ivy-switch-buffer)
  ("C-x C-b" . counsel-ibuffer)
  ("C-x f" . counsel-git)
  ("C-x C-f" . counsel-find-file)
  ("M-s M-s" . swiper-thing-at-point)
  ("C-c i" . imenu)
  ("C-c g g" . counsel-rg)
  :custom
  (ivy-use-virtual-buffers t)
  (ivy-use-selectable-prompt t)
  (enable-recursive-minibuffers t)
  (minibuffer-depth-indicate-mode 1)
  (counsel-find-file-ignore-regexp ".git/")
  (ivy-on-del-error-function 'ignore)
  :config
  (defun counsel-find-file-with-ffap ()
  "counsel-find-file file if ffap guessed"
  (interactive)
  (let ((file (ffap-guesser)))
    (if file
        (counsel-find-file file)
      (counsel-find-file))))
)

(use-package counsel-tramp
  :after counsel)

(use-package ivy-hydra
  :defer t
  :after counsel
  :ensure counsel
  :custom
  (ivy-read-action-function 'ivy-hydra-read-action))

(use-package counsel-projectile
  :hook ((after-init . counsel-projectile-mode)))

(use-package ivy-xref
  :defer t
  :bind
  ("M-m" . my/xref-push-marker-stack)
  :custom
  (xref-show-xrefs-function 'ivy-xref-show-xrefs)
  :init
  (when (>= emacs-major-version 27)
    (setq xref-show-definitions-function 'ivy-xref-show-defs))
  ;; Necessary in Emacs <27. In Emacs 27 it will affect all xref-based
  ;; commands other than xref-find-definitions (e.g. project-find-regexp) as well
  (setq xref-show-xrefs-function 'ivy-xref-show-xrefs)
  :config
  (defun my/xref-push-marker-stack ()
    "push xref marker"
    (interactive)
    (xref-push-marker-stack))
)

(use-package ivy-ghq
  :straight (:type git :host github :repo "analyticd/ivy-ghq")
  :after counsel
  :commands (ghq ivy-ghq-open)
  :config
  (defalias 'ghq 'ivy-ghq-open))

(use-package ivy-yasnippet
  :straight (:host github :repo "yuu/ivy-yasnippet")
  :after yasnippet
  :bind (("C-c y" . ivy-yasnippet)))

(pretty-hydra-define
  my/global-hydra-command-palette
  (:separator "-" :color teal :foreign-key warn :title "Global Palette" :quit-key "q")
  ("File"
    (
      ;; ("p" projectile-hydra/body "Projectile")
      ("f" counsel-find-file     "Find File")
      ;; ("d" counsel-find-dir      "Find Dir")
      ("r" counsel-recentf       "Recentf")
      ;; ("L" counsel-locate        "Locate")
      )

    ;; "Edit"
    ;; (("a" align-regexp "Align Regexp")
    ;;  ("[" origami-hydra/body "Origami")
    ;;  (";" comment-dwim "Comment"))

    "Code"
    (("G" counsel-projectile-rg            "Grep")
      ;; ("j" dumb-jump-pretty-hydra/body      "Dumb jump")
      ;; ("g" avy-hydra/body                   "Avy")
      ;; ("l" pretty-hydra-lsp/body            "LSP")
      ;; ("i" counsel-imenu                    "imenu")
      ;; ("y" yasnippet-hydra/body             "Yasnippet")
      ;; ("B" browse-at-remote                 "Browse")
      ;; ("C" blamer-show-posframe-commit-info "Bramer")
      ("g" magit-status                     "Magit"))

    "View"
    (("D" delete-other-windows      "Only This Win")
      ("h" windmove-left "focus left")
      ("j" windmove-down "focus down")
      ("k" windmove-up "focus up")
      ("l" windmove-right "focus right"))
    "Tool"
    (("SPC" major-mode-hydra         "Hydra(Major)")
      ;; ("h"   my/project-hydra         "Hydra(Project)")
      ;; ("s"   toggle-hydra/body        "Toggle switches")
      ;; ("A"   copilot-chat-hydra/body  "Copilot Chat")
      ("o"   global-org-hydra/body    "Org")
      ;; ("e"   el-get-hydra/body        "el-get")
      ;; ("k"   kibela-hydra/body        "Kibela")
      ;; ("/"   google-pretty-hydra/body "Google")
      ;; ("t"   subtools-hydra/body      "Sub Tools")
      )))

(pretty-hydra-define
  global-org-hydra
  (:separator "=" :title "Global Org commands")
  ("Main"
    (("a" org-agenda "Agenda")
      ("c" counsel-org-capture "Capture")
      ("C" org-roam-dailies-capture-today "Capture today")
      ("l" org-store-link "Store link")
      ("F" org-roam-node-find "Find")
      ("G" (lambda () (interactive)
             (rgrep (grep-read-regexp) "*"
                    (expand-file-name "~/.local/notes")))
        "Grep notes")
      ("n" (find-file org-default-notes-file) "Open Note")
      ;; ("t" my/org-tags-view-only-todo "Tagged Todo")
      ;; ("F" org-gcal-fetch "Fetch Calendar")
      ;; ("C" my/open-user-calendar "Calendar"))
      )
    "Clock"
    (("i" org-clock-in  "In")
      ("o" org-clock-out "Out")
      ("r" org-clock-in-last "Restart")
      ("x" org-clock-cancel "Cancel")
      ("j" org-clock-goto "Goto")
      ("r" org-clock-report "Report"))))

;;; general
(use-package eldoc
  :defer t
  :straight (:type built-in)
  :diminish eldoc-mode
  :config
  (defun ad:eldoc-message (f &optional string)
    (unless (active-minibuffer-window)
      (funcall f string)))
  (advice-add 'eldoc-message :around #'ad:eldoc-message))

(use-package windmove
  :defer t
  :straight (:type built-in)
  :custom
  (windmove-allow-all-windows t))

(use-package imenu-list
  :bind
  ("<f10>" . imenu-list-smart-toggle)
  :custom-face
  (imenu-list-entry-face-1 ((t (:foreground "white"))))
  :custom
  (imenu-list-focus-after-activation t)
  (imenu-list-auto-resize nil)
)

(use-package quickrun
  :defer t
  :config
  (quickrun-add-command "c++/clang 1z"
    '((:command . "clang++")
       (:exec    . ("%c -std=c++17 -Wall -pedantic-errors %o -o %e %s"
                     "%e %a"))
       (:remove  . ("%e")))
    :default "c++"))

;;; General Syntax
(use-package treesit
  :straight (:type built-in)
  :custom
  (treesit-font-lock-level 4)
  :config
  (dolist (mapping
            '(
               (sh-mode . bash-ts-mode)
               (sh-base-mode . bash-ts-mode)
               (js-json-mode json-ts-mode)
               (yaml-mode yaml-ts-mode) ; via nothing
               (conf-toml-mode . toml-ts-mode)
               (c-mode . c-ts-mode)
               (c++-mode . c++-ts-mode)
               (c-or-c++-mode . c-or-c++-ts-mode)
               (css-mode . css-ts-mode)
               (html-mode . html-ts-mode)
               (js-mode . js-ts-mode)
               (python-mode . python-ts-mode)
               (ruby-mode . ruby-ts-mode)
               (php-mode . php-ts-mode)
               ))
    (add-to-list 'major-mode-remap-alist mapping)))

(defun treesit/setup-install-grammars ()
  "Install tree-sitter grammmars"
  (interactive)
  (dolist (grammar
            '(
               (bash "https://github.com/tree-sitter/tree-sitter-bash" "v0.23.3")
               (json "https://github.com/tree-sitter/tree-sitter-json" "v0.24.8")
               (yaml "https://github.com/ikatyang/tree-sitter-yaml" "v0.5.0") ; 13
               (toml "https://github.com/tree-sitter/tree-sitter-toml" "v0.5.1") ; 13
               (kdl "https://github.com/tree-sitter-grammars/tree-sitter-kdl" "v1.1.0")
               (cmake "https://github.com/uyha/tree-sitter-cmake" "v0.7.1")
               (dockerfile "https://github.com/camdencheek/tree-sitter-dockerfile" "v0.2.0")
               (typespec "https://github.com/yuu/tree-sitter-typespec" "v0.23.0")
               (d2 "https://github.com/ravsii/tree-sitter-d2" "v0.7.2")
               (c "https://github.com/tree-sitter/tree-sitter-c" "v0.23.6")
               (cpp "https://github.com/tree-sitter/tree-sitter-cpp" "v0.23.4")
               (rust "https://github.com/tree-sitter/tree-sitter-rust" "v0.23.3")
               (haskell "https://github.com/tree-sitter/tree-sitter-haskell" "v0.23.1")
               (css "https://github.com/tree-sitter/tree-sitter-css" "v0.23.2")
               (html "https://github.com/tree-sitter/tree-sitter-html" "v0.23.2")
               (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "v0.23.1")
               (jsdoc "https://github.com/tree-sitter/tree-sitter-jsdoc" "v0.23.2")
               (tsx . ("https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "tsx/src"))
               (typescript . ("https://github.com/tree-sitter/tree-sitter-typescript" "v0.23.2" "typescript/src"))
               (prisma "https://github.com/victorhqc/tree-sitter-prisma" "v1.5.1")
               (python "https://github.com/tree-sitter/tree-sitter-python" "v0.23.6")
               (ruby "https://github.com/tree-sitter/tree-sitter-ruby" "v0.23.1")
               (php . ("https://github.com/tree-sitter/tree-sitter-php" "v0.23.12" "php/src"))
               (phpdoc "https://github.com/claytonrcarter/tree-sitter-phpdoc" "v0.1.6")
               ))
    (add-to-list 'treesit-language-source-alist grammar)
    ;; Only install `grammar' if we don't already have it
    ;; installed. However, if you want to *update* a grammar then
    ;; this obviously prevents that from happening.
    (unless (treesit-language-available-p (car grammar))
      (treesit-install-language-grammar (car grammar))))
  )

;;; Linter / Formatter
;; (use-package flycheck
;;   :defer t
;;   :init
;;   (setq display-buffer-alist '(("\\*\\(Flycheck\\|Project\\) errors\\*"
;;                           (display-buffer-in-side-window)
;;                           (side . bottom)
;;                           (window-height . 0.20)
;;                           (window-width . nil)
;;                           (dedicated . t)
;;                           (inhibit-same-window . t)
;;                           )))
;;   :custom
;;   (flycheck-check-syntax-automatically '(save))
;;   :bind (:map flycheck-mode-map
;;           ("M-n" . flycheck-next-error)
;;           ("M-p" . flycheck-previous-error))
;; )

;; (use-package flycheck-projectile
;;   :after (flycheck projectile)
;;   :bind (:map projectile-mode-map
;;           ("C-c p ! l" . flycheck-projectile-list-errors)))

(use-package flymake
  :straight (:type built-in)
  :init
  (function-put 'eglot-flymake-backend 'flymake-always-safe t)
  (setq display-buffer-alist '(("\\*Flymake diagnostics for .*\\*"
                          (display-buffer-in-side-window)
                          (side . bottom)
                          (window-height . 0.20)
                          (window-width . nil)
                          (dedicated . t)
                          (inhibit-same-window . t)
                          (window-parameters . ((no-other-window . t)))
                          )))
  :bind (:map flymake-mode-map
          ("M-n" . flymake-goto-next-error)
          ("M-p" . flymake-goto-prev-error)
          ("C-c ! l" . flymake-show-buffer-diagnostics)
          :map projectile-mode-map
          :package projectile
          ("C-c p ! l" . flymake-show-project-diagnostics)))

(use-package reformatter
  :defer t
  :bind
  ("C-c f f" . refmt-pretty-buffer)
  :config
  (defun refmt-pretty-buffer ()
    "Buffer format function that dispatches to the appropriate formatter."
    (interactive)
    (cond
      ((derived-mode-p 'web-mode 'typescript-ts-mode 'tsx-ts-mode 'php-mode 'scss-mode 'json-ts-mode 'gfm-mode)
        (refmt-oxfmt-format-buffer))
      ((derived-mode-p 'rust-mode)
        (rust-format-buffer))
      ((derived-mode-p 'prisma-mode)
        (refmt-prisma-format-buffer))
      ((derived-mode-p 'sql-mode)
        (refmt-sql-format-buffer))

      ;; 他のモードに対するフォーマッタをここに追加
      (t (message "No formatter defined for this mode."))))

  (reformatter-define refmt-prettier-format
    :program "npx"
    :args (let ((filepath (or buffer-file-name (buffer-name))))
            `("prettier" "--stdin-filepath" ,filepath))
    :lighter " prettier-auto-fmt")
  (reformatter-define refmt-biome-format
    :program "npx"
    :args (let ((filepath (or buffer-file-name (buffer-name))))
            `("biome" "check" "--write" "--stdin-file-path" ,filepath))
    :lighter " biome-auto-fmt")
  (reformatter-define refmt-oxfmt-format
    :program "npx"
    :args (let ((filepath (or buffer-file-name (buffer-name))))
            `("oxfmt" "--stdin-filepath" ,filepath))
    :lighter " oxfmt-auto-fmt")

  (reformatter-define refmt-prisma-format
    :program "npx"
    :args `("prisma" "format" ,buffer-file-name)
    :lighter " prisma-auto-fmt")
  (reformatter-define refmt-sql-format
    :program "sleek"
    :args `()
    :lighter " sql-auto-fmt")
  (reformatter-define refmt-ruby-format
    :program "bundle"
    :args `("exec", "rubocop", "-a")
    :lighter " ruby-rubocop-auto-fmt"))

;;; auto complete
;; (use-package company
;;   :bind
;;   (:map company-mode-map ("C-M-i" . company-complete))
;;   (:map company-active-map
;;     ("C-n" . company-select-next)
;;     ("C-p" . company-select-previous)
;;     ("TAB" . company-complete-selection)
;;     ("C-s" . company-filter-candidates))
;;   (:map company-search-map
;;     ("C-n" . company-select-next)
;;     ("C-p" . company-select-previous))
;;   :diminish company-mode
;;   :custom
;;   (company-idle-delay nil)
;;   (company-dabbrev-downcase nil)
;;   (company-dabbrev-ignore-case t)
;;   (completion-ignore-case t)
;;   :init
;;   (add-hook 'after-init-hook 'global-company-mode)
;;   :config
;;   (delete 'company-clang company-backends)
;;   (add-to-list 'company-backends 'company-keywords-gherkin))

(use-package corfu
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode)
  (corfu-echo-mode))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file))

;;; lsp
(use-package eglot
  :defer t
  :straight (:type built-in)
  :init
  (defalias 'lsp #'eglot)
  :custom
  (eglot-code-action-indications nil))

;; (use-package lsp-mode
;;   :commands (lsp lsp-deferred)
;;   :bind
;;   (:map lsp-mode ("C-c u d" . lsp-ui-doc-toggle))
;;   :custom
;;   (lsp-keymap-prefix "C-c l")
;;   ;; debug
;;   (lsp-print-io nil)
;;   (lsp-trace nil)
;;   (lsp-print-performance nil)
;;   ;; general
;;   (lsp-auto-guess-root t)
;;   (lsp-headerline-breadcrumb-enable nil)
;;   (gc-cons-threshold 1600000)
;;   (read-process-output-max (* 1024 32768)) ;; 32mb
;;   ;; (lsp-document-sync-method 'lsp--sync-incremental)
;;   ;; (lsp-solargraph-use-bundler t)
;;   (lsp-prefer-capf t)
;;   (lsp-warn-no-matched-clients nil)
;;   (lsp-restart 'ignore)
;;   :config
;;   (add-to-list 'lsp-language-id-configuration '(web-mode . "twig"))
;;   (lsp-dependency 'twiggy-language-server
;;     '(:system "twiggy-language-server")
;;     '(:npm :package "twiggy-language-server"
;;        :path "twiggy-language-server"))
;;   (lsp-register-client
;;     (make-lsp-client
;;       :new-connection (lsp-stdio-connection '("npx" "twiggy-language-server" "--stdio"))
;;       :activation-fn (lambda (file-name _mode)
;;                        (string-match-p "\\.twig\\'" file-name))
;;       :server-id 'twig-ls
;;       :download-server-fn (lambda (_client callback error-callback _update?)
;;                             (lsp-package-ensure 'twiggy-language-server
;;                               callback error-callback))))

;;   (lsp-register-client
;;     (make-lsp-client
;;       :new-connection (lsp-stdio-connection '("bundle" "exec" "solargraph" "stdio"))
;;       :major-modes '(ruby-mode)
;;       :server-id 'ruby-ls))

;;   (lsp-dependency 'intelephense-language-server
;;     '(:system "intelephense-language-server")
;;     '(:npm :package "intelephense"
;;        :path "intelephense"))
;;   (lsp-register-client
;;     (make-lsp-client
;;       :new-connection (lsp-stdio-connection `("intelephense" "--stdio"))
;;       :priority -1
;;       :major-modes '(php-mode)
;;       :server-id 'php-lsp
;;       :download-server-fn (lambda (_client callback error-callback _update?)
;;                             (lsp-package-ensure 'intelephense-language-server
;;                               callback error-callback)))))

;; (use-package lsp-ui
;;   :hook ((lsp-mode-hook . lsp-ui-mode))
;;   :bind
;;   (:map lsp-ui-mode-map
;;     ([remap xref-find-definitions] . lsp-ui-peek-find-definitions)
;;     ([remap xref-find-references] . lsp-ui-peek-find-references)))

;;; Debugger
;; (use-package dap-mode
;;   :config
;;   (dap-mode 1)
;;   (dap-auto-configure-mode 1))

;;; AI

;;; markup lang

;; hydora
;; ("C-c C-p" . markdown-move-up)
;; ("C-c C-n" . markdown-move-down)
(use-package markdown-mode
  :mode ("\\.md\\'" . gfm-mode)
  :bind
  (:map markdown-mode-map
    ("C-c C-u" . markdown-outline-up)
    ("C-c C-p" . markdown-outline-previous)
    ("C-c C-n" . markdown-outline-next)
    ("C-c C-f" . markdown-outline-next-same-level)
    ("C-c C-b" . markdown-outline-previous-same-level))
  :init
  ;; (add-hook 'markdown-mode-hook #'turn-off-auto-fill)
  ;; (add-hook 'markdown-mode-hook #'turn-on-visual-line-mode)
  :config
  (setopt markdown-command '("pandoc" "--from=gfm+hard_line_breaks" "--to=html5"))
  (setopt markdown-fontify-code-blocks-natively t)
  (setopt markdown-header-scaling nil)
  (setopt markdown-indent-on-enter 'indent-and-new-item)
  (setopt markdown-xhtml-body-preamble "<div class=\"markdown-body\">")
  (setopt markdown-xhtml-body-epilogue "</div>")
  (setopt markdown-css-paths (list "https://cdnjs.cloudflare.com/ajax/libs/github-markdown-css/5.8.1/github-markdown-light.min.css")))

(use-package markdown-toc)

(use-package word-wrap-mode
  :hook (visual-line-mode . word-wrap-whitespace-mode)
  :config
  (add-to-list 'word-wrap-whitespace-characters ?\]))

(use-package visual-fill-column
  :hook (visual-line-mode . visual-fill-column-mode)
  :init
  (setq visual-line-fringe-indicators '(left-curly-arrow nil))
  :config
  (setq visual-fill-column-width 120))

(use-package adaptive-wrap
  :hook (visual-line-mode . adaptive-wrap-prefix-mode))

(use-package plantuml-mode
  :mode
  (("\\.puml\\'" . plantuml-mode)
  ("\\.plantuml\\'" . plantuml-mode))
  :custom
  (plantuml-default-exec-mode 'jar)
  (plantuml-indent-level 2))

;; (use-package flycheck-plantuml
;;   :hook
;;   (plantuml-mode . flycheck-plantuml-setup)
;;   (plantuml-mode . flycheck-mode))

(use-package mermaid-mode
  :after org)

(use-package json-ts-mode
  :straight (:type built-in)
  :mode (
         ("\\.json?\\'" . json-ts-mode)
         ("\\.jsonl?\\'" . json-ts-mode)
         ("\\.jsonc?\\'" . json-ts-mode)))

(use-package yaml-ts-mode
  :straight (:type built-in)
  :mode (("\\.yml\\'" . yaml-ts-mode)
          ("\\.yaml\\'" . yaml-ts-mode)))

(use-package toml-ts-mode
  :straight (:type built-in)
  :mode (("\\.toml\\'" . toml-ts-mode)))

(use-package kdl-mode
  :straight (:host github :repo "taquangtrung/emacs-kdl-mode" :branch "main"))

(use-package csv-mode)

;;; docker
(use-package dockerfile-ts-mode
  :straight nil
  :mode (("[/\\]\\(?:Containerfile\\|Dockerfile\\)\\(?:\\.[^/\\]*\\)?\\'" . dockerfile-ts-mode)
          ("\\.dockerfile\\'" . dockerfile-ts-mode)))

;; (use-package lsp-docker
;;   :after lsp-mode
;;   :custom
;;   (lsp-docker-log-docker-supplemental-calls t)
;;   (lsp-docker-command "podman"))

(use-package graphql-mode)

(use-package terraform-mode
  :hook
  (terraform-mode-hook . terraform-format-on-save-mode))

(use-package rego-mode)

(use-package typespec-ts-mode)

;;; cpp lang
(use-package modern-cpp-font-lock
  :defer t
  :hook
  (c++-mode . modern-c++-font-lock-mode))

;; (use-package ccls
;;   :defer t
;;   :hook
;;   (c++-mode . (lambda () (lsp))))

(use-package clang-format
  :defer t)
;; (use-package company-c-headers
;;   :defer t)

;;; rust lang
(use-package rust-mode
  ;; :hook ((rust-mode . lsp-deferred))
  ;; :custom
  ;; (rust-mode-treesitter-derive t)
  :config
  (define-key rust-mode-map (kbd "C-c C-f") nil))

(use-package cargo
  :defer t
  :after rust-mode
  :hook
  (rust-mode-hook . cargo-minor-mode))

;;; swift lang
(use-package swift-mode
  :defer t)

;;; csharp
;; (use-package omnisharp
;;   :defer t
;;   :hook
;;   (csharp-mode-hook . omnisharp-mode)
;;   (csharp-mode-hook . (lambda () (add-to-list 'company-backends 'company-omnisharp))))

;;; web
(use-package web-mode
  :defer t
  :bind
  ("C-c TAB" . nil)
  ("C-c C-n". web-mode-element-end)
  ("C-c C-p". web-mode-element-beginning)
  :mode
  ("\\.html\\'" . web-mode)
  ("\\.erb\\'" . web-mode)
  ("\\.twig\\'" . web-mode)
  ("\\.astro\\'" . web-mode)
  :config
  (defcustom my-web-yas-mode-alist
    '(("erb" . erb)
       ("django" . django))
    ""
    :group 'web-mode
    :type '(repeat (cons
                     :tag "Map engine name to mode"
                     (string :tag "Engine Name")
                     (symbol :tag "Mode"))))

  :hook
  (web-mode-on-engine-setted . my-web-setup-yas)
  (web-mode . my-web-mode-twig-setup)

  :custom
  (web-mode-content-types-alist '(("jsx"  . "\\.jsx?\\'")))
  (web-mode-content-types-alist '(("jsx"  . "\\.tsx?\\'")))
  (web-mode-engines-alist
    '(("django" . "\\.twig\\'"))
  )
  ;; (flycheck-add-mode 'javascript-eslint 'web-mode)
  (web-mode-enable-auto-pairing t)
  (web-mode-enable-auto-closing t)
  (web-mode-enable-current-element-highlight t)

  :init
  (defun my-web-setup-yas ()
    "Setup yas according tof `web-mode-engine`."
    (require 'yasnippet)
    (let ((extra-mode (cdr (assoc-string web-mode-engine my-web-yas-mode-alist))))
      (when extra-mode
        (yas-activate-extra-mode extra-mode))))
  (defun my-web-mode-twig-setup ()
    "Custom setup for .twig files in web mode."
    (when (string-equal "twig" (file-name-extension buffer-file-name))
      (electric-pair-local-mode -1)))
)

(use-package emmet-mode
  :defer t
  :after web-mode
  :hook (web-mode . emmet-mode))

(use-package js-ts-mode
  :straight (:type built-in)
  :mode (("\\.js\\'" . js-ts-mode)
         ("\\.mjs\\'" . js-ts-mode)
         ("\\.cjs\\'" . js-ts-mode))
  :hook (js-ts-mode . eglot-ensure))

(use-package jsdoc
  :straight (:host github :repo "isamert/jsdoc.el"))

(use-package typescript-ts-mode
  :straight (:type built-in)
  :mode (("\\.m?ts\\'" . typescript-ts-mode))
  :hook (typescript-ts-mode . eglot-ensure))

(use-package tsx-ts-mode
  :straight (:type built-in)
  :mode (("\\.tsx\\'" . tsx-ts-mode))
  :hook (tsx-ts-mode . eglot-ensure))

(use-package tsx-ts-helper-mode
  :straight (tsx-ts-helper-mode
             :type git
             :host codeberg
             :repo "ckruse/tsx-ts-helper-mode")
  :commands (tsx-ts-helper-mode)
  :hook (tsx-ts-mode . tsx-ts-helper-mode))

;; (use-package lsp-tailwindcss
;;   :straight '(lsp-tailwindcss :type git :host github :repo "merrickluo/lsp-tailwindcss")
;;   :init (setq lsp-tailwindcss-add-on-mode t)
;;   :config
;;   (dolist (tw-major-mode
;;             '(css-mode
;;                css-ts-mode
;;                js-ts-mode
;;                typescript-mode
;;                typescript-ts-mode
;;                tsx-ts-mode
;;                clojure-mode))
;;     (add-to-list 'lsp-tailwindcss-major-modes tw-major-mode)))

;; See: https://qiita.com/watson1978/items/debafdfc49511fb173e9
;; (flycheck-define-checker ruby-rubocop
;;   "A Ruby syntax and style checker using the RuboCop tool."
;;   :command ("rubocop" "--format" "emacs"
;;              (config-file "--config" flycheck-rubocoprc) source)
;;   :error-patterns
;;   ((warning line-start
;;      (file-name) ":" line ":" column ": " (or "C" "W") ": " (message) line-end)
;;     (error line-start
;;       (file-name) ":" line ":" column ": " (or "E" "F") ": " (message) line-end))
;;   :modes (ruby-mode motion-mode))

;; (use-package rubocop
;;   :hook
;;   (ruby-mode-hook . rubocop-mode)
;;   (ruby-mode-hook . (lambda () (setq flycheck-checker 'ruby-rubocop)))
;; )

;; (straight-use-package '(compile-eslint :type git :host github :repo "Fuco1/compile-eslint"))
;; (use-package compile-eslint
;;   :ensure nil
;;   :config
;;   (push 'eslint compilation-error-regexp-alist))

;;; vtl
;; (use-package vtl-mode :defer t)

;;; php
(use-package php-ts-mode
  :straight (:type built-in)
  ;; :hook ((php-ts-mode . lsp-deferred))
  )

(use-package php-mode
  :defer t
  :config
  (define-key php-mode-map (kbd "C-c C-f") nil)
  (define-key php-mode-map (kbd "C-c C-r") nil)
  (define-key php-mode-map (kbd "C-c .") nil)
  (define-key php-mode-map (kbd "C-.") nil)
)

;; (use-package flycheck-phpstan)

;;; golang
(use-package go-mode
  :defer t)

(use-package prisma-mode
  :straight (:host github :repo "pimeys/emacs-prisma-mode" :branch "main"))

(use-package lua-mode)

(use-package protobuf-mode)

(use-package ruby-ts-mode
  :straight (:type built-in)
  :mode (("db/schemas/.*\\.schema\\'" . ruby-ts-mode))
  ;; :hook (ruby-ts-mode . lsp-deferred)
  )

(use-package conf-mode
  :defer t
  :mode
  ("\\.env\\'" . conf-mode))

(use-package peg-mode
  :straight nil
  :mode ("\\.peg\\'" . peg-mode))

(use-package slime
  :config
  (setq inferior-lisp-program "sbcl"))

(use-package visual-basic-mode
  :mode ("\\.\\(bas\\|cls\\|vbs\\)\\'" . visual-basic-mode)
  :config
  (declare-function zmacs-activate-region "ext:zmacs-activate-region"))

(use-package eww
  :bind (:map eww-mode-map
          ("n" . scroll-up)
          ("p" . scroll-down)
          ("N" . eww-next-url)
          ("P" . eww-previous-url)))

(use-package compile
  :straight (:type built-in)
  :config
  (add-to-list 'compilation-error-regexp-alist-alist
    '(biome
       "^\\([^ \n]+\\):\\([0-9]+\\):\\([0-9]+\\) lint/"
       1 2 3))
  (add-to-list 'compilation-error-regexp-alist 'biome))

(use-package docker
  :custom
  (docker-command "podman")
  (docker-compose-command "podman compose"))

(use-package nix-mode
  :mode "\\.nix\\'")

;;; 11-package.el
(use-package hl-todo
  :defer t
  :straight (:type git :host github :repo "tarsius/hl-todo")
  :custom
  (hl-todo-keyword-faces
    '(("TODO"   . "#FF0000")
       ("FIXME"  . "#FF0000")
       ("DEBUG"  . "#A020F0")
       ("GOTCHA" . "#FF4500")
       ("STUB"   . "#1E90FF"))))

(use-package google-translate
  :defer t
  :bind
  (("C-c t" . google-translate-enja-or-jaen))
  :config
  (setq google-translate-translation-directions-alist '(("en" . "ja") ("ja" . "en")))
  (defun google-translate-enja-or-jaen (&optional string)
    "Translate words in region or current position. Can also specify query with C-u"
    (interactive)
    (setq string
      (cond ((stringp string) string)
        (current-prefix-arg
          (read-string "Google Translate: "))
        ((use-region-p)
          (buffer-substring (region-beginning) (region-end)))
        (t
          (thing-at-point 'word))))
    (let* ((asciip (string-match
                     (format "\\`[%s]+\\'" "[:ascii:]’“”–")
                     string)))

      (run-at-time 0.1 nil 'deactivate-mark)
      (google-translate-translate
        (if asciip "en" "ja")
        (if asciip "ja" "en")
        string)))

  (defun remove-c-comment (args)
    (let ((text (nth 2 args)))
      (setf (nth 2 args) (replace-regexp-in-string "\n" " "
                           (replace-regexp-in-string "[ \t]*//[/*!]*[ \t]+" ""
                             (replace-regexp-in-string "[ \t]+\\(\\*[ \t]+\\)+" " " text))))
      args))

  (advice-add 'google-translate-request :filter-args #'remove-c-comment)

  :config/el-patch
  (el-patch-defun google-translate--search-tkk ()
    "Search TKK."
    (el-patch-swap
      (let ((start nil)
             (tkk nil)
             (nums '()))
        (setq start (search-forward ",tkk:'"))
        (search-forward "',")
        (backward-char 2)
        (setq tkk (buffer-substring start (point)))
        (setq nums (split-string tkk "\\."))
        (list (string-to-number (car nums))
          (string-to-number (car (cdr nums)))))
      (list 430675 2721866130)))
)

(use-package google-this
  :defer t
  :bind
  ("C-c / t" . google-this)
  ("C-c / w" . google-this-word)
  ("C-c / l" . google-this-line)
)

(use-package exec-path-from-shell
  :config
  (when (memq window-system '(mac ns x))
    (add-to-list 'exec-path-from-shell-variables "MIGEMO_DICT")
    (exec-path-from-shell-initialize)))

(use-package undo-tree
  :diminish undo-tree-mode
  :custom
  (undo-tree-history-directory-alist '(("." . "~/.cache/emacs/undo")))
  :config
  (global-undo-tree-mode))

(use-package undohist
  :defer t)

(use-package editorconfig
  :diminish editorconfig-mode
  :config
  (editorconfig-mode))

(use-package projectile
  :diminish projectile-mode
  :bind
  ("C-c p" . 'projectile-command-map)
  :custom
  (projectile-switch-project-action 'projectile-dired)
  (projectile-completion-system 'ivy)
  :config
  (projectile-mode +1)
  (when (executable-find "ghq")
    (setq projectile-known-projects
          (mapcar
           (lambda (x) (abbreviate-file-name x))
           (split-string (shell-command-to-string "ghq list --full-path")))))
)

(use-package indent-guide
  :defer t)

(use-package rg
  :config
  (rg-enable-menu)
  (setq transient-display-buffer-action
        '(display-buffer-in-side-window
          (side . bottom)
          (window-height . fit-window-to-buffer)
          (window-width . nil)
          (dedicated . t)
          (inhibit-same-window . t)
          ))
  :custom
  (rg-align-position-numbers t)
  (rg-align-position-content-separator "|")
  (rg-prioritized-type-aliases '("ts" "typescript"))
  (rg-custom-type-aliases '(("scss" . "*.scss"))))

(use-package yasnippet
  :diminish yas-minor-mode
  :bind
  (:map yas-minor-mode-map
    ("C-'". yas-expand)
    ([(tab)] . nil)
    ("TAB" . nil))
  :init
  (add-hook 'after-init-hook 'yas-global-mode))

;;; vsc
(defun magit-display-buffer-status-same-window (buffer)
  "Display BUFFER the way this has traditionally been done."
  (display-buffer
    buffer (if (with-current-buffer buffer
                 (derived-mode-p 'magit-status-mode))
             '(display-buffer-same-window)
             nil))) ; display in another window
(use-package magit
  :bind
  (("C-x c g" . magit-status))
  :config
  (set-face-foreground 'magit-branch-local "#AAFF00")
  (set-face-bold 'magit-branch-local t)
  (set-face-foreground 'magit-branch-remote "#EE4B2B")
  (set-face-bold 'magit-branch-remote t)
  :custom
  (magit-display-buffer-function 'magit-display-buffer-status-same-window)
  (magit-completing-read-function 'ivy-completing-read)
)

(use-package git-gutter
  :defer t
  :diminish git-gutter-mode
  :init (global-git-gutter-mode)
)

;;; org-mode
(use-package org
  :straight t
  :bind
  (("C-c a" . 'org-agenda)
    ("C-c c" . 'org-capture))
  :custom-face
  (org-drawer ((t (:foreground "hot pink"))))
  :custom
  (org-directory (expand-file-name "~/.local/notes/"))
  (org-mobile-directory "~/.local/mnt/mobileorg")
  (org-mobile-files (seq-filter (lambda (file)
                                   (not (or (string-match-p "_archive\\.org$" file)
                                            (string-match-p "/roam/" file))))
                                 (directory-files-recursively org-directory "\\.org$")))
  (org-mobile-inbox-for-pull (concat org-directory "from-mobile.org"))
  (org-mobile-agendas '("a"))
  (org-default-notes-file (concat org-directory "notes.org"))
  (org-agenda-files (seq-filter (lambda (file)
                                   (not (or (string-match-p "_archive\\.org$" file)
                                            (string-match-p "/roam/" file))))
                                 (directory-files-recursively org-directory "\\.org$")))
  (org-outline-path-complete-in-steps nil)
  (org-archive-location (concat org-directory "archive/%s_archive.org::"))
  (org-refile-targets
    `((,(seq-filter (lambda (file)
                      (not (string-match-p "archive" file)))
          (directory-files-recursively org-directory "\\.org$"))
        :maxlevel . 1)))
  (org-log-done 'time)
  (org-tag-alist '(("meeting" . ?m) ("office" . ?o) ("document" . ?d) ("kitting" . ?k) ("study" . ?s) ("travel" . ?t) ))
  (org-capture-templates
    '(("t" "Task" entry (file+headline "~/.local/notes/tasks.org" "Tasks") "* TODO %?")
       ("n" "Note" entry (file+headline org-default-notes-file "Notes") "* %?")
       ("c" "Note With Mark" entry (file+headline org-default-notes-file "Notes") "* %?\n %i\n %a")))
  (org-todo-keyword-faces
    '(("TODO"      :inherit (org-todo) :foreground "#D9A0A0" :weight bold)
       ("DONE"      :inherit (org-todo) :foreground "#BCE5BC" :weight bold)))
  (org-src-tab-acts-natively t)
  (org-startup-folded t)
  (org-use-speed-commands t)
  (org-fontify-todo-headline t)
  (org-hide-emphasis-markers t)
  (org-num-skip-unnumbered t)
  (org-html-validation-link nil)
  (org-display-remote-inline-images 'cache)
  (org-startup-truncated nil)
  :config
  (org-babel-do-load-languages
    'org-babel-load-languages
    '(
       (shell . t)
       (emacs-lisp . emacs-lisp)
       (lisp . t)
       (dot . t)
       (makefile . makefile)
       (sql . t)
       (sqlite . t)
       ))
  (set-face-attribute 'org-headline-todo nil :foreground (face-attribute 'default :foreground))
  (set-face-attribute 'org-headline-done nil :foreground "#BCE5BC")
  (set-face-attribute 'org-level-1 nil :foreground "#ECBC9C")
  (set-face-attribute 'org-level-2 nil :foreground "#89C5C8")
  (set-face-attribute 'org-level-3 nil :foreground "#89C5C8")
  (dolist (pair '(
                   ("ts" . typescript-ts)
                   ("tsx" . tsx-ts)
                   ("zx" . js-ts)
                   ("dockerfile" . dockerfile-ts)
                   ("json" . json-ts)
                   ("yaml" . yaml-ts)
                   ("typespec" . typespec-ts)
                   ))
    (setf (alist-get (car pair) org-src-lang-modes nil nil #'string=)
      (cdr pair)))

  (defun org-babel-execute:zx (body params)
    "Execute a zx code block using zx CLI."
    (let* ((tmp (org-babel-temp-file "zx-" ".mjs"))
           (cmd (format "zx %s" (shell-quote-argument tmp))))
      (with-temp-file tmp (insert body))
      (org-babel-eval cmd "")))

  :mode-hydra
  (org-mode (:title "Org")
    ("Insert"
      (("l" org-insert-link "Link"))

      "Roam"
      (("i" org-roam-node-insert "Roam Node Insert")
        ("t" org-roam-buffer-toggle "Toggle Roam Buffer")
        ("a" org-roam-alias-add "Add Roam Alias"))

      "Edit"
      (("A" org-archive-subtree "Archive"))

      "Clock"
      (("p" org-pomodoro "Pomodoro"))

      "View"
      (("N" org-toggle-narrow-to-subtree "Toggle Subtree")
        ;; ("D" my/org-clock-toggle-display "Toggle Display")
        ("L" org-toggle-link-display "Toggle Link Display"))
      )))

(defun org-find-file (file)
  "open file with org-directory"
  (interactive
    (list (let ((default-directory org-directory))
            (counsel-find-file))))
  (find-file file))

(use-package org-bullets
  :hook (org-mode . org-bullets-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-bullets-bullet-list
    '(
       "◉"
       "○"
       "◆"
       "✿"
       ;; ♥ ● ◇ ✚ ✜ ☯ ◆ ♠ ♣ ♦ ☢ ❀ ◆ ◖ ▶
       ;; ► • ★
       )))

(use-package org-phscroll
  :straight (:host github :repo "misohena/phscroll"))

(use-package org-roam
  :custom
  (org-roam-directory (file-truename (concat org-directory "roam")))
  (org-roam-capture-templates
    '(("d" "default" plain "%?"
        :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                  "#+STARTUP: indent showall\n#+title: ${title}\n")
        :unnarrowed t)))
  )

(use-package org-pomodoro
  :custom
  (org-pomodoro-ask-upon-killing t)
  (org-pomodoro-format "T %s")
  (org-pomodoro-short-break-format "C %s")
  (org-pomodoro-long-break-format  "N %s")
  (org-pomodoro-start-sound-args "--volume 0.1")
  (org-pomodoro-finished-sound-args "--volume 0.1")
  (org-pomodoro-short-break-sound-args "--volume 0.1")
  (org-pomodoro-long-break-sound-args "--volume 0.1")
  :hook
  (org-pomodoro-started . (lambda () (alert
                                       "T Let's focus for 25 minutes!"
                                       :title "org-pomodoro")))
  (org-pomodoro-finished . (lambda () (alert
                                        "C Well done! Take a break."
                                        :title "org-pomodoro"))))

; format: machine opencode.ai login org-ai password <pass>
; key value: (auth-source-pick-first-password :host "opencode.ai" :user "org-ai")
(use-package org-ai
  :after yasnippet
  :commands (org-ai-mode
              org-ai-global-mode)
  :hook ((after-init . (org-ai-global-mode))
          (org-mode-hook . org-ai-mode))
  :custom
  (org-ai-service 'openai)
  (org-ai-default-chat-model "opencode/deepseek-v4.1-flash")
  (org-ai-default-max-tokens 2000)
  (org-ai-openai-api-token "dummy")
  :config
  (setq org-ai-openai-chat-endpoint "http://ai.tailde36a.ts.net/v1/chat/completions")

  ;; opencode は会話ごとに安定した x-opencode-session ヘッダを要求する。
  ;; C-c C-, A のブロック挿入時に :session <uuid> を書き込み、リクエスト時に読む。
  (require 'org-id)
  (advice-add 'org-insert-structure-template :filter-args
    (lambda (args)
      (if (equal (car args) "ai")
        (list (concat "ai :session " (org-id-uuid)))
        args)))

  (defvar-local my/opencode-session nil) ; ブロック外 (org-ai-prompt 等) の fallback
  (advice-add 'org-ai--get-headers :filter-return
    (lambda (headers)
      (cons `("x-opencode-session"
               . ,(or (and (derived-mode-p 'org-mode)
                        (when-let ((ctx (org-ai-special-block)))
                          (alist-get :session (org-ai-get-block-info ctx))))
                    my/opencode-session
                    (setq my/opencode-session (org-id-uuid))))
        headers)))

  (org-ai-install-yasnippets))

(use-package org-side-tree)

(use-package ob-rust
  :after org
  :config
  (org-babel-do-load-languages
    'org-babel-load-languages
    (append org-babel-load-languages
      '(
         (rust . t)
         ))))

(use-package ob-mermaid
  :after org
  :config
  (org-babel-do-load-languages
    'org-babel-load-languages
    (append org-babel-load-languages
      '(
         (mermaid . t)
         ))))

(use-package ox-gfm
  :straight (:host github :repo "yuu/ox-gfm"))

(use-package mandal-org
  :straight (:host github :repo "askdkc/mandal-org")
  :bind (("C-c m n" . mandal-org-open-or-create))
  :config
  (setopt mandal-org-directory "~/.local/notes/mandala/"))

; tramp-container
;; (use-package docker-tramp
;;   :custom
;;   (docker-tramp-use-names t))

(use-package yeetube
  :straight (:repo "https://github.com/emacsmirror/yeetube.git")
  :init (define-prefix-command 'my/yeetube-map)
  :custom
  (yeetube-results-limit  50)
  (yeetube-mpv-additional-flags '("--no-video"))
  :bind (("C-c y" . 'my/yeetube-map)
          :map my/yeetube-map
	  ("s" . 'yeetube-search)
	  ("b" . 'yeetube-play-saved-video)
	  ("d" . 'yeetube-download-videos)
	  ("p" . 'yeetube-mpv-toggle-pause)
	  ("v" . 'yeetube-mpv-toggle-video)
	  ("V" . 'yeetube-mpv-toggle-no-video-flag)
	  ("k" . 'yeetube-remove-saved-video)))

(use-package migemo
  :if (executable-find "cmigemo")
  :commands (migemo-init)
  :defer t
  :init
  (add-hook 'emacs-startup-hook 'migemo-init)
  :config
  (setq migemo-command "cmigemo")
  (setq migemo-options '("-q" "--emacs"))
  (setq migemo-dictionary (getenv "MIGEMO_DICT"))
  (setq migemo-user-dictionary nil)
  (setq migemo-regex-dictionary nil)
  (setq migemo-coding-system 'utf-8-unix))

(use-package pdf-tools
  :mode ("\\.pdf\\'" . pdf-view-mode))
(use-package nov
  :straight (:repo "https://depp.brause.cc/nov.el.git"))

(use-package feature-mode
  :custom
  (feature-default-language "ja")
  (feature-i18n-file "~/.local/share/gherkin/gherkin-languages.json"))

(use-package string-inflection
  :straight (:type git :host github :repo "akicho8/string-inflection"))

;; ターミナルで C-, 等の修飾キーを区別して受け取る (kitty keyboard protocol)
;(use-package kkp
;  :config
;  (global-kkp-mode +1))

(use-package ghostel)

(use-package d2-mode)

(use-package ob-d2
  :after org
  :config
  (org-babel-do-load-languages
    'org-babel-load-languages
    (append org-babel-load-languages
      '(
         (d2 . t)
         ))))

;;; 10-package.el ends here
