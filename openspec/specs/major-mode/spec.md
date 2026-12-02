# major-mode Specification

## Purpose

Define the `obschanges-ts-mode` major mode for openSUSE `.changes` files: how it is
activated, what it derives from, and how it behaves when the grammar is missing.

## Requirements

### Requirement: Major mode definition
The package SHALL provide an interactive major mode `obschanges-ts-mode`, derived from `text-mode`,
that enables tree-sitter parsing of the buffer with the `obschanges` language.

#### Scenario: Enabling the mode
- **WHEN** the user runs `M-x obschanges-ts-mode` in a buffer and the grammar is available
- **THEN** an `obschanges` tree-sitter parser is created for the buffer and `major-mode` is
  `obschanges-ts-mode`

### Requirement: Prose editing support
Because it derives from `text-mode`, the mode SHALL inherit `text-mode` behaviour for prose, so that
spell-checking and filling apply to the whole text of an entry.

#### Scenario: Spell-checking entry text
- **WHEN** `flyspell-mode` is enabled in an `obschanges-ts-mode` buffer
- **THEN** the prose of items and continuation lines is checked

### Requirement: File association
The package SHALL associate files whose names end in `.changes` with `obschanges-ts-mode` through
`auto-mode-alist`.

#### Scenario: Opening a changes file
- **WHEN** the user visits `foo.changes`
- **THEN** `obschanges-ts-mode` is activated

### Requirement: Grammar availability handling
The mode SHALL NOT fail with an obscure error when the `obschanges` grammar is not installed. It
SHALL emit a clear message naming the missing grammar, and the package SHALL register the grammar
source in `treesit-language-source-alist` so that `treesit-install-language-grammar` can install it.

#### Scenario: Grammar missing
- **WHEN** `obschanges-ts-mode` is enabled and `(treesit-ready-p 'obschanges)` is nil
- **THEN** the buffer is left usable in a fallback state and a message explains that the grammar
  must be installed

#### Scenario: Installing the grammar
- **WHEN** the user runs `M-x treesit-install-language-grammar` and selects `obschanges`
- **THEN** the source repository defaults to `https://github.com/imobachgs/tree-sitter-obschanges`
