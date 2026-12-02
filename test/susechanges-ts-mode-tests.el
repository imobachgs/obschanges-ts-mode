;;; susechanges-ts-mode-tests.el --- Tests for susechanges-ts-mode -*- lexical-binding: t; -*-

;;; Code:

(require 'ert)
(require 'imenu)
(require 'cl-lib)
(require 'susechanges-ts-mode)

(when-let* ((dir (getenv "SUSECHANGES_GRAMMAR_DIR")))
  (add-to-list 'treesit-extra-load-path dir))

(defconst susechanges-test--sample
  "-------------------------------------------------------------------
Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>

- Fix crash (bsc#12948) and gh#owner/repo#42
  continued line with CVE-2024-12345 and jsc#PED-17039.

-------------------------------------------------------------------
Tue Dec  1 10:00:00 UTC 2026 - John Roe <john@example.com>

- Initial version
"
  "Sample changes file with two entries.")

(defmacro susechanges-test--with-buffer (&rest body)
  "Run BODY in a `susechanges-ts-mode' buffer holding the sample."
  `(progn
     (skip-unless (treesit-ready-p 'susechanges t))
     (with-temp-buffer
       (insert susechanges-test--sample)
       (susechanges-ts-mode)
       (font-lock-ensure)
       (goto-char (point-min))
       ,@body)))

(defun susechanges-test--face-at (regexp)
  "Return the face at the start of the first match of REGEXP."
  (goto-char (point-min))
  (re-search-forward regexp)
  (get-text-property (match-beginning 0) 'face))

(defun susechanges-test--faces (face)
  "Return t if FACE is among the faces at point."
  (memq face (ensure-list (get-text-property (point) 'face))))

(ert-deftest susechanges-ts-mode-test-activation ()
  (susechanges-test--with-buffer
   (should (eq major-mode 'susechanges-ts-mode))
   (should (derived-mode-p 'text-mode))
   (should (treesit-parser-list))
   (should (eq (treesit-parser-language (car (treesit-parser-list))) 'susechanges))))

(ert-deftest susechanges-ts-mode-test-auto-mode-alist ()
  (let ((found (cl-find-if (lambda (e) (string-match (car e) "pkg/foo.changes"))
                           auto-mode-alist)))
    (should (eq (cdr found) 'susechanges-ts-mode))))

(ert-deftest susechanges-ts-mode-test-source-alist ()
  (should (equal (cadr (assq 'susechanges treesit-language-source-alist))
                 "https://github.com/imobachgs/tree-sitter-susechanges")))

(ert-deftest susechanges-ts-mode-test-faces ()
  (susechanges-test--with-buffer
   (should (eq (susechanges-test--face-at "^-----") 'font-lock-delimiter-face))
   (should (eq (susechanges-test--face-at "Wed") 'font-lock-constant-face))
   (should (eq (susechanges-test--face-at "07:06:28") 'font-lock-number-face))
   (should (eq (susechanges-test--face-at "Jane Doe") 'font-lock-function-name-face))
   (should (eq (susechanges-test--face-at "<jane@") 'font-lock-doc-face))
   (should (eq (susechanges-test--face-at "^- ") 'font-lock-keyword-face))
   (should (eq (susechanges-test--face-at "bsc#12948") 'link))
   (should (eq (susechanges-test--face-at "gh#owner/repo#42") 'link))
   (should (eq (susechanges-test--face-at "CVE-2024-12345") 'link))
   (should (eq (susechanges-test--face-at "jsc#PED-17039") 'link))))

(ert-deftest susechanges-ts-mode-test-reference-extent ()
  (susechanges-test--with-buffer
   (re-search-forward "bsc#12948")
   (should (eq (get-text-property (1- (point)) 'face) 'link))
   (should-not (get-text-property (point) 'face))))

(ert-deftest susechanges-ts-mode-test-plain-text-unfaced ()
  (susechanges-test--with-buffer
   (should-not (susechanges-test--face-at "Fix crash"))
   (should-not (susechanges-test--face-at "continued line"))))

(ert-deftest susechanges-ts-mode-test-feature-levels ()
  (susechanges-test--with-buffer
   (setq-local treesit-font-lock-level 1)
   (treesit-font-lock-recompute-features)
   (font-lock-flush)
   (font-lock-ensure)
   (should-not (eq (susechanges-test--face-at "bsc#12948") 'link))
   (should (eq (susechanges-test--face-at "Wed") 'font-lock-constant-face))))

(ert-deftest susechanges-ts-mode-test-imenu ()
  (susechanges-test--with-buffer
   (let ((index (imenu--make-index-alist t)))
     (let ((entries (cdr (assoc "Entry" index))))
       (should (= (length entries) 2))
       (should (string-match-p "Dec  2 07:06:28 UTC 2026 — Jane Doe" (car (nth 0 entries))))
       (should (string-match-p "John Roe" (car (nth 1 entries))))))))

(ert-deftest susechanges-ts-mode-test-defun-movement ()
  (susechanges-test--with-buffer
   (re-search-forward "continued line")
   (beginning-of-defun)
   (should (= (point) (point-min)))
   (re-search-forward "Initial")
   (beginning-of-defun)
   (should (looking-at "-----"))
   (should (> (point) (point-min)))
   (beginning-of-defun)
   (should (= (point) (point-min)))))

(ert-deftest susechanges-ts-mode-test-text-mode-parent ()
  (susechanges-test--with-buffer
   (should (eq (get 'susechanges-ts-mode 'derived-mode-parent) 'text-mode))))

(ert-deftest susechanges-ts-mode-test-missing-grammar ()
  (let ((treesit-extra-load-path nil)
        (messages nil))
    (cl-letf (((symbol-function 'treesit-ready-p) (lambda (&rest _) nil))
              ((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (with-temp-buffer
        (insert susechanges-test--sample)
        (susechanges-ts-mode)
        (should (eq major-mode 'susechanges-ts-mode))
        (should-not (treesit-parser-list))
        (should (cl-some (lambda (m) (string-match-p "susechanges" m)) messages))
        (should (cl-some (lambda (m) (string-match-p "treesit-install-language-grammar" m))
                         messages))))))

(provide 'susechanges-ts-mode-tests)
;;; susechanges-ts-mode-tests.el ends here
