;;; obschanges-ts-mode-tests.el --- Tests for obschanges-ts-mode -*- lexical-binding: t; -*-

;;; Code:

(require 'ert)
(require 'imenu)
(require 'cl-lib)
(require 'obschanges-ts-mode)

(when-let* ((dir (getenv "OBSCHANGES_GRAMMAR_DIR")))
  (add-to-list 'treesit-extra-load-path dir))

(defconst obschanges-test--sample
  "-------------------------------------------------------------------
Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>

- Fix crash (bsc#12948) and gh#owner/repo#42
  continued line with CVE-2024-12345 and jsc#PED-17039.

-------------------------------------------------------------------
Tue Dec  1 10:00:00 UTC 2026 - John Roe <john@example.com>

- Initial version (abc#111)
"
  "Sample changes file with two entries.")

(defmacro obschanges-test--with-buffer (&rest body)
  "Run BODY in a `obschanges-ts-mode' buffer holding the sample."
  `(progn
     (skip-unless (treesit-ready-p 'obschanges t))
     (with-temp-buffer
       (insert obschanges-test--sample)
       (obschanges-ts-mode)
       (font-lock-ensure)
       (goto-char (point-min))
       ,@body)))

(defun obschanges-test--face-at (regexp)
  "Return the face at the start of the first match of REGEXP."
  (goto-char (point-min))
  (re-search-forward regexp)
  (get-text-property (match-beginning 0) 'face))

(defun obschanges-test--faces (face)
  "Return t if FACE is among the faces at point."
  (memq face (ensure-list (get-text-property (point) 'face))))

(ert-deftest obschanges-ts-mode-test-activation ()
  (obschanges-test--with-buffer
   (should (eq major-mode 'obschanges-ts-mode))
   (should (derived-mode-p 'text-mode))
   (should (treesit-parser-list))
   (should (eq (treesit-parser-language (car (treesit-parser-list))) 'obschanges))))

(ert-deftest obschanges-ts-mode-test-auto-mode-alist ()
  (let ((found (cl-find-if (lambda (e) (string-match (car e) "pkg/foo.changes"))
                           auto-mode-alist)))
    (should (eq (cdr found) 'obschanges-ts-mode))))

(ert-deftest obschanges-ts-mode-test-source-alist ()
  (should (equal (cadr (assq 'obschanges treesit-language-source-alist))
                 "https://github.com/imobachgs/tree-sitter-obschanges")))

(ert-deftest obschanges-ts-mode-test-faces ()
  (obschanges-test--with-buffer
   (should (eq (obschanges-test--face-at "^-----") 'font-lock-delimiter-face))
   (should (eq (obschanges-test--face-at "Wed") 'font-lock-constant-face))
   (should (eq (obschanges-test--face-at "07:06:28") 'font-lock-number-face))
   (should (eq (obschanges-test--face-at "Jane Doe") 'font-lock-function-name-face))
   (should (eq (obschanges-test--face-at "<jane@") 'font-lock-doc-face))
   (should (eq (obschanges-test--face-at "^- ") 'font-lock-keyword-face))
   (should (eq (obschanges-test--face-at "bsc#12948") 'link))
   (should (eq (obschanges-test--face-at "gh#owner/repo#42") 'link))
   (should (eq (obschanges-test--face-at "CVE-2024-12345") 'link))
   (should (eq (obschanges-test--face-at "jsc#PED-17039") 'link))
   (should (eq (obschanges-test--face-at "abc#111") 'link))))

(ert-deftest obschanges-ts-mode-test-reference-extent ()
  (obschanges-test--with-buffer
   (re-search-forward "bsc#12948")
   (should (eq (get-text-property (1- (point)) 'face) 'link))
   (should-not (get-text-property (point) 'face))))

(ert-deftest obschanges-ts-mode-test-plain-text-unfaced ()
  (obschanges-test--with-buffer
   (should-not (obschanges-test--face-at "Fix crash"))
   (should-not (obschanges-test--face-at "continued line"))))

(ert-deftest obschanges-ts-mode-test-feature-levels ()
  (obschanges-test--with-buffer
   (setq-local treesit-font-lock-level 1)
   (treesit-font-lock-recompute-features)
   (font-lock-flush)
   (font-lock-ensure)
   (should-not (eq (obschanges-test--face-at "bsc#12948") 'link))
   (should (eq (obschanges-test--face-at "Wed") 'font-lock-constant-face))))

(ert-deftest obschanges-ts-mode-test-imenu ()
  (obschanges-test--with-buffer
   (let ((index (imenu--make-index-alist t)))
     (let ((entries (cdr (assoc "Entry" index))))
       (should (= (length entries) 2))
       (should (string-match-p "Dec  2 07:06:28 UTC 2026 — Jane Doe" (car (nth 0 entries))))
       (should (string-match-p "John Roe" (car (nth 1 entries))))))))

(ert-deftest obschanges-ts-mode-test-defun-movement ()
  (obschanges-test--with-buffer
   (re-search-forward "continued line")
   (beginning-of-defun)
   (should (= (point) (point-min)))
   (re-search-forward "Initial")
   (beginning-of-defun)
   (should (looking-at "-----"))
   (should (> (point) (point-min)))
   (beginning-of-defun)
   (should (= (point) (point-min)))))

(ert-deftest obschanges-ts-mode-test-text-mode-parent ()
  (obschanges-test--with-buffer
   (should (eq (get 'obschanges-ts-mode 'derived-mode-parent) 'text-mode))))

(ert-deftest obschanges-ts-mode-test-missing-grammar ()
  (let ((treesit-extra-load-path nil)
        (messages nil))
    (cl-letf (((symbol-function 'treesit-ready-p) (lambda (&rest _) nil))
              ((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (with-temp-buffer
        (insert obschanges-test--sample)
        (obschanges-ts-mode)
        (should (eq major-mode 'obschanges-ts-mode))
        (should-not (treesit-parser-list))
        (should (cl-some (lambda (m) (string-match-p "obschanges" m)) messages))
        (should (cl-some (lambda (m) (string-match-p "treesit-install-language-grammar" m))
                         messages))))))

(provide 'obschanges-ts-mode-tests)
;;; obschanges-ts-mode-tests.el ends here
