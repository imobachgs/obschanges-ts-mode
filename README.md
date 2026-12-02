# obschanges-ts-mode

An Emacs major mode for (open)SUSE `.changes` files, built on the
[tree-sitter-obschanges](https://github.com/imobachgs/tree-sitter-obschanges) grammar.

## Requirements

- Emacs 29.1 or later, built with tree-sitter support.
- The `obschanges` grammar. Install it with:

  `M-x treesit-install-language-grammar RET obschanges RET`

## Installation

```elisp
(add-to-list 'load-path "/path/to/obschanges-ts-mode")
(require 'obschanges-ts-mode)
```

Files ending in `.changes` open in `obschanges-ts-mode` automatically.

## Features

- Font-lock for separators, dates, authors, bullets and references (`bsc#`, `gh#`, `jsc#`,
  `CVE-`...).
- Clickable references: `mouse-1`/`mouse-2` or `RET` on a reference opens its URL, and `C-c C-o`
  follows the reference at point (see below).
- `imenu` listing of change entries.
- `beginning-of-defun`/`end-of-defun` move between entries; outline support on Emacs 30+.
- Derived from `text-mode`, so spell-checking and filling work on entry text.

## Reference links

References such as `bsc#12345` are turned into links. These prefixes work out of the box: `bsc`,
`boo`, `jsc`, `gh` (`gh#owner/repo#42`) and `CVE`. Add your own, or override a default, with
`obschanges-ts-mode-reference-urls`, an alist from prefix to a URL template (`{id}` is the text
after `#`) or to a function that receives the whole reference text and returns a URL or nil:

```elisp
(setq obschanges-ts-mode-reference-urls
      '(("bnc" . "https://bugzilla.novell.com/show_bug.cgi?id={id}")
        ("abc" . my-abc-reference-url)))
```

References with an unknown prefix are highlighted but not clickable. After changing the option, run
`M-x font-lock-flush` in open buffers. Turning off the `reference` font-lock feature disables the
links too.

## Updating the datetime

`M-x obschanges-ts-mode-now` replaces the datetime in the header of the entry at point with the
current time, in UTC and in the format of changes files (`Wed Dec  2 07:06:28 UTC 2026`). It is
not bound to any key by default; bind it to whatever you like:

```elisp
(use-package obschanges-ts-mode
  :bind (:map obschanges-ts-mode-map
         ("C-c C-d" . obschanges-ts-mode-now)))
```

## Tests

```
emacs -Q --batch -L . -l test/obschanges-ts-mode-tests.el -f ert-run-tests-batch-and-exit
```

Tests are skipped if the grammar is not installed. Set `OBSCHANGES_GRAMMAR_DIR` to a directory
containing `libtree-sitter-obschanges.so` to use a grammar outside the default load path.
