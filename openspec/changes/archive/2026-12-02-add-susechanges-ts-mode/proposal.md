## Why

openSUSE/SUSE packages record their history in `.changes` files, which have no tree-sitter-based
Emacs support. The `tree-sitter-susechanges` grammar now parses this format, so an Emacs major mode
can provide accurate highlighting and structural navigation instead of ad-hoc regexp font-lock.

## What Changes

- Add a new Emacs package `susechanges-ts-mode` (single-file `susechanges-ts-mode.el`, Emacs 29+
  with built-in tree-sitter support).
- Provide `susechanges-ts-mode`, a major mode derived from `text-mode`, activated for `*.changes`
  files and only when the `susechanges` grammar is available.
- Provide tree-sitter font-lock rules for the nodes exposed by the grammar (separator, datetime
  parts, author name/email, bullet, reference).
- Provide `imenu` and `outline`/`treesit-defun` navigation based on `change` entries.
- Provide a helper to install the grammar from
  `https://github.com/imobachgs/tree-sitter-susechanges` via `treesit-language-source-alist`.
- Out of scope: inserting new changelog entries (e.g. `osc vc`), buffer-wide reformatting, linting,
  and plain-text/spell-check styling beyond font-lock.

## Capabilities

### New Capabilities
- `major-mode`: the `susechanges-ts-mode` definition, file association, and grammar
  availability/installation handling.
- `syntax-highlighting`: tree-sitter font-lock of changes file nodes.
- `navigation`: imenu, outline and defun-style navigation over change entries.

### Modified Capabilities
<!-- None: no existing specs. -->

## Impact

- New files in the repo root: `susechanges-ts-mode.el`, ERT tests under `test/`, and a README.
- Runtime dependency: Emacs ≥ 29.1 built with tree-sitter, plus the compiled `susechanges` grammar
  library.
- No impact on other packages; `auto-mode-alist` gains an entry for `\.changes\'`.
