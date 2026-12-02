# susechanges-ts-mode

An Emacs major mode for (open)SUSE `.changes` files, built on the
[tree-sitter-susechanges](https://github.com/imobachgs/tree-sitter-susechanges) grammar.

## Requirements

- Emacs 29.1 or later, built with tree-sitter support.
- The `susechanges` grammar. Install it with:

  `M-x treesit-install-language-grammar RET susechanges RET`

## Installation

```elisp
(add-to-list 'load-path "/path/to/susechanges-ts-mode")
(require 'susechanges-ts-mode)
```

Files ending in `.changes` open in `susechanges-ts-mode` automatically.

## Features

- Font-lock for separators, dates, authors, bullets and references (`bsc#`, `gh#`, `jsc#`,
  `CVE-`...).
- `imenu` listing of change entries.
- `beginning-of-defun`/`end-of-defun` move between entries; outline support on Emacs 30+.
- Derived from `text-mode`, so spell-checking and filling work on entry text.

## Tests

```
emacs -Q --batch -L . -l test/susechanges-ts-mode-tests.el -f ert-run-tests-batch-and-exit
```

Tests are skipped if the grammar is not installed. Set `SUSECHANGES_GRAMMAR_DIR` to a directory
containing `libtree-sitter-susechanges.so` to use a grammar outside the default load path.
