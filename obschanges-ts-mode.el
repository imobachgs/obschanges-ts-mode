;;; obschanges-ts-mode.el --- Tree-sitter mode for (open)SUSE changes files -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Imobach González Sosa

;; Author: Imobach González Sosa <igonzalezsosa@suse.com>
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: languages, tree-sitter, obs, suse
;; URL: https://github.com/imobachgs/obschanges-ts-mode

;; This file is not part of GNU Emacs.

;;; Commentary:

;; A major mode for (open)SUSE `.changes' files built on top of the
;; `obschanges' tree-sitter grammar:
;;
;;   https://github.com/imobachgs/tree-sitter-obschanges
;;
;; It provides font-lock, imenu and defun/outline-style navigation over
;; change entries.  The grammar can be installed with
;; `M-x treesit-install-language-grammar RET obschanges RET'.

;;; Code:

(require 'treesit)
(eval-when-compile (require 'rx))

(declare-function treesit-node-text "treesit.c")
(declare-function treesit-search-subtree "treesit.c")

(add-to-list 'treesit-language-source-alist
             '(obschanges "https://github.com/imobachgs/tree-sitter-obschanges"))

(defvar obschanges-ts-mode--font-lock-settings
  (treesit-font-lock-rules
   :language 'obschanges
   :feature 'delimiter
   '((separator) @font-lock-delimiter-face
     (header "-" @font-lock-delimiter-face))

   :language 'obschanges
   :feature 'header
   '((dow) @font-lock-constant-face
     (month) @font-lock-constant-face
     (tz) @font-lock-constant-face
     (dom) @font-lock-number-face
     (time) @font-lock-number-face
     (year) @font-lock-number-face
     (author (name) @font-lock-function-name-face)
     (email) @font-lock-doc-face)

   :language 'obschanges
   :feature 'bullet
   '((bullet) @font-lock-keyword-face)

   :language 'obschanges
   :feature 'reference
   '((reference) @link))
  "Tree-sitter font-lock settings for `obschanges-ts-mode'.")

(defun obschanges-ts-mode--entry-name (node)
  "Return the imenu label for the `change' NODE.

The label is made of the entry date and the name of its author."
  (let ((datetime (treesit-search-subtree node "\\`datetime\\'"))
        (name (treesit-search-subtree node "\\`name\\'")))
    (string-join
     (delq nil (list (and datetime (treesit-node-text datetime t))
                     (and name (treesit-node-text name t))))
     " — ")))

(defun obschanges-ts-mode--outline-p (node)
  "Return non-nil if NODE is an outline heading, i.e. a `change' entry."
  (equal (treesit-node-type node) "change"))

;;;###autoload
(define-derived-mode obschanges-ts-mode text-mode "OBS-Changes"
  "Major mode for editing (open)SUSE changes files, powered by tree-sitter."
  (if (not (treesit-ready-p 'obschanges t))
      (message "obschanges-ts-mode: the `obschanges' tree-sitter grammar is not \
available; install it with M-x treesit-install-language-grammar RET obschanges RET")
    (treesit-parser-create 'obschanges)

    ;; Font-lock.
    (setq-local treesit-font-lock-settings obschanges-ts-mode--font-lock-settings)
    (setq-local treesit-font-lock-feature-list
                '((delimiter header)
                  (bullet reference)
                  ()
                  ()))

    ;; Navigation: each `change' node is a defun, an imenu entry and a heading.
    (setq-local treesit-defun-type-regexp (rx bos "change" eos))
    (setq-local treesit-defun-name-func #'obschanges-ts-mode--entry-name)
    (setq-local treesit-simple-imenu-settings
                `(("Entry" ,(rx bos "change" eos) nil
                   obschanges-ts-mode--entry-name)))
    (when (boundp 'treesit-outline-predicate)
      (setq-local treesit-outline-predicate #'obschanges-ts-mode--outline-p))

    (treesit-major-mode-setup)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.changes\\'" . obschanges-ts-mode))

(provide 'obschanges-ts-mode)
;;; obschanges-ts-mode.el ends here
