;;; susechanges-ts-mode.el --- Tree-sitter mode for (open)SUSE changes files -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Imobach González Sosa

;; Author: Imobach González Sosa <igonzalezsosa@suse.com>
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: languages, tree-sitter, suse
;; URL: https://github.com/imobachgs/susechanges-ts-mode

;; This file is not part of GNU Emacs.

;;; Commentary:

;; A major mode for (open)SUSE `.changes' files built on top of the
;; `susechanges' tree-sitter grammar:
;;
;;   https://github.com/imobachgs/tree-sitter-susechanges
;;
;; It provides font-lock, imenu and defun/outline-style navigation over
;; change entries.  The grammar can be installed with
;; `M-x treesit-install-language-grammar RET susechanges RET'.

;;; Code:

(require 'treesit)
(eval-when-compile (require 'rx))

(declare-function treesit-node-text "treesit.c")
(declare-function treesit-search-subtree "treesit.c")

(add-to-list 'treesit-language-source-alist
             '(susechanges "https://github.com/imobachgs/tree-sitter-susechanges"))

(defvar susechanges-ts-mode--font-lock-settings
  (treesit-font-lock-rules
   :language 'susechanges
   :feature 'delimiter
   '((separator) @font-lock-delimiter-face
     (header "-" @font-lock-delimiter-face))

   :language 'susechanges
   :feature 'header
   '((dow) @font-lock-constant-face
     (month) @font-lock-constant-face
     (tz) @font-lock-constant-face
     (dom) @font-lock-number-face
     (time) @font-lock-number-face
     (year) @font-lock-number-face
     (author (name) @font-lock-function-name-face)
     (email) @font-lock-doc-face)

   :language 'susechanges
   :feature 'bullet
   '((bullet) @font-lock-keyword-face)

   :language 'susechanges
   :feature 'reference
   '((reference) @link))
  "Tree-sitter font-lock settings for `susechanges-ts-mode'.")

(defun susechanges-ts-mode--entry-name (node)
  "Return the imenu label for the `change' NODE.

The label is made of the entry date and the name of its author."
  (let ((datetime (treesit-search-subtree node "\\`datetime\\'"))
        (name (treesit-search-subtree node "\\`name\\'")))
    (string-join
     (delq nil (list (and datetime (treesit-node-text datetime t))
                     (and name (treesit-node-text name t))))
     " — ")))

(defun susechanges-ts-mode--outline-p (node)
  "Return non-nil if NODE is an outline heading, i.e. a `change' entry."
  (equal (treesit-node-type node) "change"))

;;;###autoload
(define-derived-mode susechanges-ts-mode text-mode "SUSE-Changes"
  "Major mode for editing (open)SUSE changes files, powered by tree-sitter."
  (if (not (treesit-ready-p 'susechanges t))
      (message "susechanges-ts-mode: the `susechanges' tree-sitter grammar is not \
available; install it with M-x treesit-install-language-grammar RET susechanges RET")
    (treesit-parser-create 'susechanges)

    ;; Font-lock.
    (setq-local treesit-font-lock-settings susechanges-ts-mode--font-lock-settings)
    (setq-local treesit-font-lock-feature-list
                '((delimiter header)
                  (bullet reference)
                  ()
                  ()))

    ;; Navigation: each `change' node is a defun, an imenu entry and a heading.
    (setq-local treesit-defun-type-regexp (rx bos "change" eos))
    (setq-local treesit-defun-name-func #'susechanges-ts-mode--entry-name)
    (setq-local treesit-simple-imenu-settings
                `(("Entry" ,(rx bos "change" eos) nil
                   susechanges-ts-mode--entry-name)))
    (when (boundp 'treesit-outline-predicate)
      (setq-local treesit-outline-predicate #'susechanges-ts-mode--outline-p))

    (treesit-major-mode-setup)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.changes\\'" . susechanges-ts-mode))

(provide 'susechanges-ts-mode)
;;; susechanges-ts-mode.el ends here
