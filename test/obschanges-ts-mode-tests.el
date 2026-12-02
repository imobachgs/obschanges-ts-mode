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

;;; Reference links

(defmacro obschanges-test--with-urls (alist &rest body)
  "Run BODY with `obschanges-ts-mode-reference-urls' bound to ALIST."
  `(let ((obschanges-ts-mode-reference-urls ,alist)) ,@body))

(ert-deftest obschanges-ts-mode-test-url-template ()
  (obschanges-test--with-urls '(("abc" . "https://tracker.example/{id}"))
    (should (equal (obschanges-ts-mode-reference-url "abc#111")
                   "https://tracker.example/111"))))

(ert-deftest obschanges-ts-mode-test-url-function ()
  (obschanges-test--with-urls
      (list (cons "abc" (lambda (text) (concat "https://x.example/" text))))
    (should (equal (obschanges-ts-mode-reference-url "abc#111")
                   "https://x.example/abc#111"))))

(ert-deftest obschanges-ts-mode-test-url-override-default ()
  (obschanges-test--with-urls '(("bsc" . "https://mine.example/{id}"))
    (should (equal (obschanges-ts-mode-reference-url "bsc#12345")
                   "https://mine.example/12345")))
  (obschanges-test--with-urls nil
    (should (equal (obschanges-ts-mode-reference-url "bsc#12345")
                   "https://bugzilla.suse.com/show_bug.cgi?id=12345"))))

(ert-deftest obschanges-ts-mode-test-url-unknown-or-nil ()
  (obschanges-test--with-urls (list (cons "nil" #'ignore))
    (should-not (obschanges-ts-mode-reference-url "zzz#1"))
    (should-not (obschanges-ts-mode-reference-url "nil#1"))
    (should-not (obschanges-ts-mode-reference-url "plain text"))))

(ert-deftest obschanges-ts-mode-test-url-function-error ()
  (obschanges-test--with-urls (list (cons "bad" (lambda (_) (error "Boom"))))
    (cl-letf (((symbol-function 'message) #'ignore))
      (should-not (obschanges-ts-mode-reference-url "bad#1")))))

(ert-deftest obschanges-ts-mode-test-url-defaults ()
  (obschanges-test--with-urls nil
    (dolist (case '(("bsc#12345" . "https://bugzilla.suse.com/show_bug.cgi?id=12345")
                    ("boo#7" . "https://bugzilla.opensuse.org/show_bug.cgi?id=7")
                    ("jsc#PED-17039" . "https://jira.suse.com/browse/PED-17039")
                    ("gh#agama-project/agama#42"
                     . "https://github.com/agama-project/agama/issues/42")
                    ("CVE-2024-12345" . "https://www.cve.org/CVERecord?id=CVE-2024-12345")))
      (should (equal (obschanges-ts-mode-reference-url (car case)) (cdr case))))))

(ert-deftest obschanges-ts-mode-test-clickable-properties ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (re-search-forward "bsc#12948")
     (let ((pos (match-beginning 0)))
       (should (equal (get-text-property pos 'help-echo)
                      "https://bugzilla.suse.com/show_bug.cgi?id=12948"))
       (should (eq (get-text-property pos 'mouse-face) 'highlight))
       (should (eq (lookup-key (get-text-property pos 'keymap) (kbd "RET"))
                   'obschanges-ts-mode-follow-reference))
       (should (eq (lookup-key (get-text-property pos 'keymap) [mouse-2])
                   'obschanges-ts-mode-follow-reference-at-mouse))
       (should (eq (get-text-property pos 'face) 'link))))))

(ert-deftest obschanges-ts-mode-test-unmapped-reference-inert ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (re-search-forward "abc#111")
     (let ((pos (match-beginning 0)))
       (should (eq (get-text-property pos 'face) 'link))
       (should-not (get-text-property pos 'keymap))
       (should-not (get-text-property pos 'help-echo))))))

(ert-deftest obschanges-ts-mode-test-follow-command ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (let (opened)
       (cl-letf (((symbol-function 'browse-url) (lambda (url &rest _) (setq opened url))))
         (re-search-forward "bsc#12948")
         (goto-char (+ (match-beginning 0) 2))
         (should (eq (key-binding (kbd "C-c C-o")) 'obschanges-ts-mode-follow-reference))
         (call-interactively #'obschanges-ts-mode-follow-reference)
         (should (equal opened "https://bugzilla.suse.com/show_bug.cgi?id=12948"))
         (setq opened nil)
         (goto-char (point-min))
         (should-error (obschanges-ts-mode-follow-reference) :type 'user-error)
         (re-search-forward "Fix crash")
         (should-error (obschanges-ts-mode-follow-reference) :type 'user-error)
         (should-not opened))))))

(ert-deftest obschanges-ts-mode-test-mouse-click ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (let (opened)
       (cl-letf (((symbol-function 'browse-url) (lambda (url &rest _) (setq opened url)))
                 ((symbol-function 'mouse-set-point)
                  (lambda (_event &rest _) (re-search-forward "bsc#12948") (backward-char 3))))
         (obschanges-ts-mode-follow-reference-at-mouse nil)
         (should (equal opened "https://bugzilla.suse.com/show_bug.cgi?id=12948")))))))

(ert-deftest obschanges-ts-mode-test-links-follow-feature ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (setq-local treesit-font-lock-level 1)
     (treesit-font-lock-recompute-features)
     (font-lock-flush)
     (font-lock-ensure)
     (re-search-forward "bsc#12948")
     (should-not (get-text-property (match-beginning 0) 'keymap))
     (should-not (get-text-property (match-beginning 0) 'help-echo)))))

(ert-deftest obschanges-ts-mode-test-links-track-edits ()
  (obschanges-test--with-urls nil
    (obschanges-test--with-buffer
     (re-search-forward "bsc#12948")
     (let ((pos (match-beginning 0)))
       (replace-match "bsc#54321")
       (font-lock-ensure)
       (should (equal (get-text-property pos 'help-echo)
                      "https://bugzilla.suse.com/show_bug.cgi?id=54321"))
       (goto-char pos)
       (re-search-forward "bsc#54321")
       (replace-match "xsc#54321")
       (font-lock-ensure)
       (should-not (get-text-property pos 'keymap))))))

;;; Entry timestamp

(defun obschanges-test--stub-time (year month day)
  "Return a time for YEAR-MONTH-DAY 07:06:28 UTC."
  (encode-time (list 28 6 7 day month year nil nil t)))

(defmacro obschanges-test--at-time (time &rest body)
  "Run BODY with the current time stubbed to TIME."
  `(cl-letf (((symbol-function 'obschanges-ts-mode--current-time) (lambda () ,time)))
     ,@body))

(ert-deftest obschanges-ts-mode-test-now-refreshes-header ()
  (obschanges-test--with-buffer
   (obschanges-test--at-time (obschanges-test--stub-time 2027 1 5)
     (re-search-forward "John Roe")
     (obschanges-ts-mode-now)
     (should (string-match-p
              "^Tue Jan  5 07:06:28 UTC 2027 - John Roe <john@example.com>$"
              (buffer-string))))))

(ert-deftest obschanges-ts-mode-test-now-only-entry-at-point ()
  (obschanges-test--with-buffer
   (let ((before (buffer-string)))
     (obschanges-test--at-time (obschanges-test--stub-time 2026 12 15)
       (re-search-forward "Fix crash")
       (obschanges-ts-mode-now)
       (let ((after (buffer-string)))
         (should (string-match-p "^Tue Dec 15 07:06:28 UTC 2026 - Jane Doe" after))
         (should (string-match-p "^Tue Dec  1 10:00:00 UTC 2026 - John Roe" after))
         (should-not (equal before after)))))))

(ert-deftest obschanges-ts-mode-test-now-keeps-rest-and-point ()
  (obschanges-test--with-buffer
   (obschanges-test--at-time (obschanges-test--stub-time 2026 12 2)
     (re-search-forward "continued line")
     (let ((offset (- (point) (point-min)))
           (tail (buffer-substring (point) (point-max))))
       (obschanges-ts-mode-now)
       (should (= (point) (+ (point-min) offset)))
       (should (equal (buffer-substring (point) (point-max)) tail))
       (should (equal (buffer-substring (point-min) (+ (point-min) 67 1))
                      (concat (make-string 67 ?-) "\n")))))))

(ert-deftest obschanges-ts-mode-test-now-point-after-longer-time ()
  (obschanges-test--with-buffer
   ;; Make the old datetime one character shorter, to test the point shift.
   (goto-char (point-min))
   (re-search-forward "Dec  2")
   (replace-match "Dec 2")
   (font-lock-ensure)
   (re-search-forward "Jane Doe")
   (let ((tail-len (- (point-max) (point))))
     (obschanges-test--at-time (obschanges-test--stub-time 2026 12 2)
       (obschanges-ts-mode-now))
     (should (= (- (point-max) (point)) tail-len))
     (should (looking-back "Jane Doe" (- (point) 8))))))

(ert-deftest obschanges-ts-mode-test-now-locale-independent ()
  (obschanges-test--with-buffer
   (let ((system-time-locale "de_DE.UTF-8"))
     (obschanges-test--at-time (obschanges-test--stub-time 2026 12 2)
       (should (equal (obschanges-ts-mode--now-string)
                      "Wed Dec  2 07:06:28 UTC 2026"))
       (should (equal (let ((system-time-locale "es_ES.UTF-8"))
                        (obschanges-ts-mode--now-string))
                      "Wed Dec  2 07:06:28 UTC 2026"))))))

(ert-deftest obschanges-ts-mode-test-now-outside-entry ()
  (skip-unless (treesit-ready-p 'obschanges t))
  (with-temp-buffer
    (insert "just some text\n")
    (obschanges-ts-mode)
    (goto-char (point-min))
    (let ((before (buffer-string)))
      (should-error (obschanges-ts-mode-now) :type 'user-error)
      (should (equal (buffer-string) before))))
  (with-temp-buffer
    (obschanges-ts-mode)
    (should-error (obschanges-ts-mode-now) :type 'user-error)
    (should (equal (buffer-string) ""))))

(ert-deftest obschanges-ts-mode-test-now-unbound-by-default ()
  (should-not (where-is-internal 'obschanges-ts-mode-now obschanges-ts-mode-map)))

(provide 'obschanges-ts-mode-tests)
;;; obschanges-ts-mode-tests.el ends here
