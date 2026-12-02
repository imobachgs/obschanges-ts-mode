## Context

See proposal.md. The `tree-sitter-susechanges` grammar has no `extras` (whitespace is significant)
and exposes only: `separator`, `header`, `datetime` (`dow`, `month`, `dom`, `time`, `tz`, `year`),
`author` (`name`, `email`), `item`, `bullet`, `continuation`, `reference`, and the root
`change`/`source_file`. Plain text is deliberately not in the tree. The repo's
`queries/highlights.scm` uses tree-sitter-CLI capture names (`@punctuation.delimiter`,
`@markup.link.label`, ...) which do not map directly to Emacs features. Target: Emacs 31.1 installed
locally; minimum supported 29.1.

## Goals / Non-Goals

**Goals:**
- A small, idiomatic `*-ts-mode` following Emacs core conventions (`treesit-font-lock-rules`,
  `treesit-major-mode-setup`).
- Testable with ERT in batch mode.

**Non-Goals:**
- Editing helpers (new entry insertion, date updating), indentation logic beyond defaults,
  spell-check configuration.
- Bundling or compiling the grammar.

## Decisions

- **Single file `susechanges-ts-mode.el`**, derived from `text-mode`. Entries are mostly prose that
  the grammar leaves out of the tree, so spell-checking (`flyspell-mode` checks all text in
  `text-mode`, but only comments and strings in `prog-mode`) and filling (`M-q`, `auto-fill-mode`)
  should work on it. This follows `markdown-ts-mode` and `yaml-ts-mode`. Alternative: `prog-mode` —
  rejected because the format has no code, comments or strings.
- **Font-lock rules written natively in Elisp** with `:language 'susechanges`, `:feature` and
  `:override`, mapped to built-in faces (`font-lock-delimiter-face`, `font-lock-constant-face`,
  `font-lock-number-face`, `font-lock-string-face`, `font-lock-function-name-face` for author name,
  `font-lock-doc-face` for email, `font-lock-keyword-face` for bullet, `link` for reference).
  Alternative: load the grammar's `highlights.scm` — rejected because capture names do not match
  Emacs' face mapping and it would add a runtime file dependency.
- **Features**: `delimiter`, `header`, `bullet`, `reference` spread over
  `treesit-font-lock-feature-list` levels so all are on by default.
- **Grammar installation** via `add-to-list 'treesit-language-source-alist '(susechanges
  "https://github.com/imobachgs/tree-sitter-susechanges")`, plus a graceful check `(treesit-ready-p
  'susechanges)` in the mode body; no automatic download (surprising network use). When missing,
  fall back to `fundamental`-like behaviour with a `message`.
- **Navigation**: `treesit-defun-type-regexp` = `change`; `treesit-simple-imenu-settings` of
  `("Entry" "\\`change\\'" nil <name-fn>)`, name function builds "datetime — author name" from child
  nodes; outline via `treesit-outline-predicate` (Emacs 30+) where available, guarded by `boundp`.
- **File association** `("\\.changes\\'" . susechanges-ts-mode)` autoloaded. Optionally remap
  nothing else.
- **Tests**: ERT tests in `test/susechanges-ts-mode-tests.el` using sample changes content, skipped
  (`ert-skip`) when the grammar is not installed; `Makefile`/Eask-free: run with `emacs -Q --batch
  -l ert`.

## Risks / Trade-offs

- [Grammar node names change upstream] → Pin queries to current names; tests catch breakage; query
  compile errors surface in tests.
- [Grammar missing in CI/dev machine] → Tests skip with clear reason; README documents `M-x
  treesit-install-language-grammar`.
- [Emacs 29 lacks `treesit-outline-predicate`/some APIs] → Guard Emacs 30+ features; declare
  `Package-Requires: ((emacs "29.1"))`.
- [`.changes` extension also used elsewhere] → Accepted; users can override `auto-mode-alist`.
