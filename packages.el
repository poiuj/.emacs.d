;; -*- lexical-binding: t; -*-

(require 'package)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)

(setq package-archive-priorities
      '(("gnu" . 1)
        ("nongnu" . 1)
        ("melpa" . 2)))

(use-package use-package
  :custom
  (use-package-always-ensure t))

(use-package exec-path-from-shell
  :if (eq window-system 'ns)
  :config
  (exec-path-from-shell-copy-env "PATH")
  ;; Try to find gls after exec path is patched
  (custom-reevaluate-setting 'insert-directory-program))

(use-package which-key
  :ensure nil
  :custom (which-key-mode t))

(use-package magit
  :bind ("C-c m" . magit-status))

(use-package paredit
  :hook
  (emacs-lisp-mode lisp-interaction-mode))

(use-package flycheck)

(use-package lsp-mode
  :init
  (defun my/lsp-mode-setup-completion ()
    (add-to-list 'completion-category-overrides
                 '(lsp-capf (styles orderless))))
  (setq lsp-keymap-prefix "C-c l")
  :custom
  (lsp-enable-snippet nil)
  (lsp-idle-delay 0.5)
  (lsp-completion-provider :none)
  :hook (((c-mode c-ts-mode c++-mode c++-ts-mode) . lsp)
         (lsp-completion-mode . my/lsp-mode-setup-completion)
         (lsp-mode . lsp-enable-which-key-integration))
  :commands lsp)

(use-package rustic
  :config
  (push 'rustic-clippy flycheck-checkers)
  :custom
  (rustic-lsp-server 'rust-analyzer))

(use-package lsp-pyright
  :init
  (defun my/init-lsp-pyright ()
    (require 'lsp-pyright)
    (lsp-deferred))
  :hook (python-mode . my/init-lsp-pyright))

(use-package corfu
  :custom
  (global-corfu-mode t)
  (corfu-auto t)
  (corfu-quit-no-match 'separator)
  :config
  (keymap-unset corfu-map "RET")
  :hook
  ((corfu-mode . corfu-popupinfo-mode)
   (corfu-mode . corfu-echo-mode))
  :bind
  ("TAB" . corfu-complete)
  (:map corfu-map
        ("M-j" . corfu-quick-complete)))

(use-package cape
  :bind ("C-c p" . cape-prefix-map)
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file))

(use-package dabbrev
  :ensure nil
  :config
  (add-to-list 'dabbrev-ignored-buffer-regexps "\\` ")
  (add-to-list 'dabbrev-ignored-buffer-modes 'authinfo-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'doc-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'pdf-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'tags-table-mode))

(use-package org
  :ensure nil
  :bind
  (:map org-mode-map
        ("C-c a" . org-agenda))
  (:repeat-map my/org-repeat-map
               ("n" . org-next-visible-heading)
               ("p" . org-previous-visible-heading)
               ("f" . org-forward-heading-same-level)
               ("b" . org-backward-heading-same-level)
               ("^" . org-up-element)
               ("u" . org-up-element)
               ("_" . org-down-element)
               ("d" . org-down-element)
               ("TAB" . org-cycle)
               ("SPC" . org-shiftright)))

(use-package typescript-mode
  :custom
  (typescript-indent-level 2))

(use-package dired
  :ensure nil
  :custom
  (dired-kill-when-opening-new-dired-buffer t))

(use-package emacs-lisp-mode
  :ensure nil
  :bind
  (:map emacs-lisp-mode-map
        ("M-?" . xref-find-references)))

(use-package multiple-cursors
  :bind ("C-c C-m l" . mc/edit-lines))

(use-package jq-mode)

(use-package mustache-mode)

(use-package multi-line)

(use-package monokai-pro-theme
  :config
  (load-theme 'monokai-pro t))

(use-package flyspell
  :ensure nil
  :hook
  (text-mode
   (prog-mode . flyspell-prog-mode))
  :config
  (unbind-key "C-," flyspell-mode-map)
  (unbind-key "C-;" flyspell-mode-map)
  (unbind-key "C-." flyspell-mode-map))

(use-package yasnippet-snippets)

(use-package yasnippet
  :hook (prog-mode . yas-minor-mode)
  :config
  (yas-reload-all))

(use-package yasnippet-capf
  :after cape
  :config
  (add-to-list 'completion-at-point-functions #'yasnippet-capf))

(use-package vertico
  :init
  (vertico-mode))

(use-package vertico-directory
  :after vertico
  :ensure nil
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package vertico-quick
  :after vertico
  :ensure nil
  :bind (:map vertico-map
              ("M-j" . vertico-quick-exit)
              ("M-J" . vertico-quick-insert)))

(use-package vertico-suspend
  :after vertico
  :ensure nil
  :bind ("M-Z" . vertico-suspend))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion))))
  (completion-category-defaults nil))

(use-package marginalia
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode))

(use-package consult
  :bind (([remap switch-to-buffer] . consult-buffer)
         ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
         ([remap goto-line] . consult-goto-line)
         ([remap imenu] . consult-imenu)
         ("C-c c l" . consult-line)
         ("C-c c d" . consult-find)
         ("C-c c r" . consult-ripgrep)
         ("C-c c g" . consult-git-grep)
         ("C-c c m" . consult-mark)))

(use-package consult-lsp
  :after (lsp consult))

(use-package git-gutter
  :init
  (global-git-gutter-mode +1)
  :bind
  ("C-x v =" . git-gutter:popup-hunk)
  ("C-x v n" . git-gutter:next-hunk)
  ("C-x v p" . git-gutter:previous-hunk)
  ("C-x v s" . git-gutter:stage-hunk)
  ("C-x v r" . git-gutter:revert-hunk)
  (:repeat-map my/git-gutter-repeat-map
               ("n" . git-gutter:next-hunk)
               ("p" . git-gutter:previous-hunk)
               ("s" . git-gutter:stage-hunk)
               ("r" . git-gutter:revert-hunk)
               :exit
               ("c" . magit-commit))
  :custom
  (git-gutter:ask-p nil))

(use-package gdb-mi
  :ensure nil
  :custom
  (gdb-many-windows t))

(use-package repeat
  :ensure nil
  :init (repeat-mode))

(use-package frame
  :ensure nil
  :bind
  (:repeat-map my/frame-repeat-map
               ("o" . other-frame)
               ("0" . delete-frame)))

(use-package smerge-mode
  :ensure nil
  :bind
  (:repeat-map my/smerge-conflicts-map
               ("n" . smerge-next)
               ("p" . smerge-prev)
               ("u" . smerge-keep-upper)
               ("l" . smerge-keep-lower)
               ("a" . smerge-keep-all)))

(use-package embark
  :init
  (setq prefix-help-command #'embark-prefix-help-command)
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))
  :config
  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package avy
  :bind ("M-j" . avy-goto-char)
  :config
  (defun avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)
  (setf (alist-get ?. avy-dispatch-alist) 'avy-action-embark))

(use-package ace-window
  :bind ("M-o" . ace-window))

(use-package markdown-ts-mode
  :ensure nil
  :mode ("\\.md\\'" "\\.mdx\\'" "\\.markdown\\'")
  :config
  (require 'markdown-ts-mode-x))
(use-package markdown-mermaid)

(use-package ruby-mode
  :ensure nil
  :custom
  (ruby-insert-encoding-magic-comment nil))

(use-package ruby-end
  :hook ruby-mode)

(use-package protobuf-mode)

;;; global stuff
(use-package emacs
  :ensure nil
  :bind
  ([remap isearch-forward] . isearch-forward-regexp)
  ([remap isearch-backward] . isearch-backward-regexp)
  ([remap query-replace] . query-replace-regexp)
  ([remap list-buffers] . ibuffer)

  ("C-^" . enlarge-window)
  ("C-}" . enlarge-window-horizontally)

  ("C-x r a" . string-insert-rectangle)

  ([remap zap-to-char] . zap-up-to-char)

  ("C-c l s" . sort-lines)
  ("C-c l d" . delete-duplicate-lines)

  ;; my utilities
  ("C-c M-w" . my/save-file-path)
  ("C-c M-u" . my/upcase-last-sexp)
  ("C-c n" . my/clean-and-indent-buffer)

  :custom
  (treesit-enabled-modes t)
  (tab-always-indent 'complete)
  (text-mode-ispell-word-completion nil)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (read-file-name-completion-ignore-case t)

  ;; disable TLS 1.0 and 1.1
  (gnutls-algorithm-priority "NORMAL:-VERS-TLS1.1:-VERS-TLS1.0")

  (enable-recursive-minibuffers t)

  :config
  ;; Make the following shortcuts work over a terminal. To work it
  ;; requires to configure the terminal emulator accordingly.
  (define-key input-decode-map "\e[100~" (kbd "C-."))
  (define-key input-decode-map "\e[101~" (kbd "C-;"))
  (define-key input-decode-map "\e[102~" (kbd "C-,"))

  (minibuffer-depth-indicate-mode 1))

(use-package emacs
  :ensure nil
  :if (eq system-type 'darwin)
  :custom
  (ns-command-modifier 'control)
  (ns-option-modifier 'meta)
  (ns-control-modifier 'super))
