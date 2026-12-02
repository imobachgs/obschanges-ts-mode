## 1. Package skeleton

- [x] 1.1 Create `susechanges-ts-mode.el` with header (`Package-Requires: ((emacs "29.1"))`),
      `lexical-binding`, `(require 'treesit)`, and `provide`
- [x] 1.2 Register the grammar in `treesit-language-source-alist` for `susechanges`
- [x] 1.3 Add `defgroup`/`defcustom` for nothing beyond what is needed (none expected); add README
      with install instructions

## 2. Major mode

- [x] 2.1 Define `susechanges-ts-mode` via `define-derived-mode` from `text-mode`
- [x] 2.2 In the body, check `(treesit-ready-p 'susechanges)`; if not ready, `message` explaining
      how to install the grammar and skip tree-sitter setup
- [x] 2.3 Create the parser and call `treesit-major-mode-setup`
- [x] 2.4 Verify `text-mode` inheritance (`derived-mode-p 'text-mode`, `flyspell-mode` works)
- [x] 2.5 Add autoloaded `auto-mode-alist` entry for `\.changes\'`

## 3. Syntax highlighting

- [x] 3.1 Define `susechanges-ts-mode--font-lock-settings` with `treesit-font-lock-rules` for
      delimiter, header (datetime parts, author name/email), bullet and reference nodes
- [x] 3.2 Set `treesit-font-lock-feature-list` and `treesit-font-lock-settings` in the mode

## 4. Navigation

- [x] 4.1 Set `treesit-defun-type-regexp` to `change` and implement the imenu name function; set
      `treesit-simple-imenu-settings`
- [x] 4.2 Configure outline support (guarded for Emacs 30+) treating each change as a heading

## 5. Tests and docs

- [x] 5.1 Add ERT tests in `test/susechanges-ts-mode-tests.el` (skip when grammar missing): mode
      activation, `auto-mode-alist`, faces on date/author/reference, plain text unfaced, imenu
      entries, `beginning-of-defun`
- [x] 5.2 Verify the missing-grammar path produces the message without error
- [x] 5.3 Run tests with `emacs -Q --batch -L . -l test/susechanges-ts-mode-tests.el -f
      ert-run-tests-batch-and-exit`; also byte-compile with no warnings
