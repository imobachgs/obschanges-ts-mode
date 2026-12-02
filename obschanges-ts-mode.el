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

(defgroup obschanges nil
  "Major mode for (open)SUSE changes files."
  :group 'languages
  :prefix "obschanges-ts-mode-")

(defun obschanges-ts-mode--github-url (text)
  "Return the GitHub issue URL for the `gh#owner/repo#N' reference TEXT."
  (when (string-match "\\`gh#\\([^/#]+/[^/#]+\\)#\\([0-9]+\\)\\'" text)
    (format "https://github.com/%s/issues/%s"
            (match-string 1 text) (match-string 2 text))))

(defun obschanges-ts-mode--cve-url (text)
  "Return the CVE record URL for the `CVE-YYYY-NNNN' reference TEXT."
  (when (string-match-p "\\`CVE-[0-9]+-[0-9]+\\'" text)
    (concat "https://www.cve.org/CVERecord?id=" text)))

(defconst obschanges-ts-mode-default-reference-urls
  `(("bsc" . "https://bugzilla.suse.com/show_bug.cgi?id={id}")
    ("boo" . "https://bugzilla.opensuse.org/show_bug.cgi?id={id}")
    ("jsc" . "https://jira.suse.com/browse/{id}")
    ("gh" . obschanges-ts-mode--github-url)
    ("CVE" . obschanges-ts-mode--cve-url))
  "Built-in mapping from reference prefixes to URLs.
See `obschanges-ts-mode-reference-urls' for the format.")

(defcustom obschanges-ts-mode-reference-urls nil
  "Mapping from reference prefixes to URLs, tried before the defaults.

Each element is (PREFIX . TARGET).  PREFIX is the text before the `#'
of a reference (for example \"bsc\" for `bsc#12345'), or \"CVE\" for
CVE identifiers.  TARGET is either:

- a string template, where {id} is replaced with the text after the `#';
- a function called with the whole reference text, which returns a URL
  string or nil when no link is wanted.

Entries here take precedence over `obschanges-ts-mode-default-reference-urls'.
After changing it, refontify open buffers with `font-lock-flush'."
  :type '(alist :key-type (string :tag "Prefix")
                :value-type (choice (string :tag "URL template with {id}")
                                    (function :tag "Function")))
  :group 'obschanges)

(defun obschanges-ts-mode-reference-url (text)
  "Return the URL for the reference TEXT, or nil if there is none.
TEXT is a reference such as \"bsc#12345\".  See
`obschanges-ts-mode-reference-urls'."
  (let* ((prefix (cond ((string-prefix-p "CVE-" text) "CVE")
                       ((string-match "\\`\\([^#]+\\)#" text)
                        (match-string 1 text))))
         (entry (and prefix
                     (or (assoc prefix obschanges-ts-mode-reference-urls)
                         (assoc prefix obschanges-ts-mode-default-reference-urls))))
         (target (cdr entry)))
    (condition-case err
        (cond
         ((stringp target)
          (let ((id (if (string-match "#\\(.*\\)\\'" text)
                        (match-string 1 text)
                      text)))
            (string-replace "{id}" id target)))
         ((functionp target) (funcall target text)))
      (error
       (message "obschanges-ts-mode: error resolving `%s': %s"
                text (error-message-string err))
       nil))))

(defun obschanges-ts-mode-follow-reference ()
  "Open the URL of the reference at point with `browse-url'."
  (interactive)
  (let* ((pos (point))
         (node (treesit-node-at pos 'obschanges))
         (url (and node
                   (equal (treesit-node-type node) "reference")
                   (<= (treesit-node-start node) pos)
                   (< pos (treesit-node-end node))
                   (obschanges-ts-mode-reference-url
                    (treesit-node-text node t)))))
    (unless url
      (user-error "No reference with a known URL at point"))
    (browse-url url)))

(defun obschanges-ts-mode-follow-reference-at-mouse (event)
  "Open the URL of the reference clicked in mouse EVENT."
  (interactive "e")
  (mouse-set-point event)
  (obschanges-ts-mode-follow-reference))

(defvar-keymap obschanges-ts-mode--link-map
  :doc "Keymap active on clickable references."
  "<mouse-1>" #'obschanges-ts-mode-follow-reference-at-mouse
  "<mouse-2>" #'obschanges-ts-mode-follow-reference-at-mouse
  "RET" #'obschanges-ts-mode-follow-reference)

(defvar-keymap obschanges-ts-mode-map
  :doc "Keymap for `obschanges-ts-mode'."
  "C-c C-o" #'obschanges-ts-mode-follow-reference)

(defun obschanges-ts-mode--fontify-reference (node override start end &rest _)
  "Fontify the `reference' NODE as a link, clickable when it has a URL.
OVERRIDE, START and END are as in `treesit-font-lock-rules' functions."
  (treesit-fontify-with-override
   (max start (treesit-node-start node)) (min end (treesit-node-end node))
   'link override)
  (when-let* ((url (obschanges-ts-mode-reference-url (treesit-node-text node t))))
    (add-text-properties
     (treesit-node-start node) (treesit-node-end node)
     (list 'help-echo url
           'mouse-face 'highlight
           'follow-link t
           'keymap obschanges-ts-mode--link-map))))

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
   '((reference) @obschanges-ts-mode--fontify-reference))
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

(defun obschanges-ts-mode--current-time ()
  "Return the current time.  A separate function so tests can stub it."
  (current-time))

(defun obschanges-ts-mode--now-string ()
  "Return the current UTC date and time in the format of changes files.
For example: \"Wed Dec  2 07:06:28 UTC 2026\".  Weekday and month are always
in English, whatever the user's locale."
  (let ((system-time-locale "C"))
    (format-time-string "%a %b %e %H:%M:%S UTC %Y"
                        (obschanges-ts-mode--current-time) t)))

;;;###autoload
(defun obschanges-ts-mode-now ()
  "Set the datetime of the entry at point to the current time.
The new value is in UTC.  The rest of the entry header is not modified."
  (interactive)
  (let* ((pos (point))
         (leaf (treesit-node-at pos 'obschanges))
         (entry (and leaf
                     (treesit-parent-until
                      leaf (lambda (n) (equal (treesit-node-type n) "change")) t)))
         (datetime (and entry (treesit-search-subtree entry "\\`datetime\\'"))))
    (unless datetime
      (user-error "Point is not in a change entry with a datetime"))
    (let* ((start (treesit-node-start datetime))
           (end (treesit-node-end datetime))
           (new (obschanges-ts-mode--now-string))
           ;; How many characters longer (or shorter) the new datetime is than
           ;; the old one.  Usually 0, but the old text may be formatted
           ;; differently (e.g. "Dec 2" with a single space).  Text after the
           ;; datetime shifts by this amount, so point must be moved with it.
           (delta (- (length new) (- end start))))
      (goto-char start)
      (delete-region start end)
      (insert new)
      ;; Keep point where it was relative to the text around the datetime.
      (goto-char (cond ((>= pos end) (+ pos delta))
                       (t (min pos (+ start (length new)))))))))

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
    (setq-local font-lock-extra-managed-props
                (append '(help-echo mouse-face follow-link keymap)
                        font-lock-extra-managed-props))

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
