# navigation Specification

## Purpose

Let users move through and index a `.changes` file by change entry, through imenu,
defun-style movement and outline headings.

## Requirements

### Requirement: Imenu over change entries
The mode SHALL set `treesit-simple-imenu-settings` so that each `change` node appears in `imenu`,
labelled with its datetime and author name.

#### Scenario: Listing entries
- **WHEN** the user invokes `imenu` in a file with three change entries
- **THEN** three entries are listed, newest first as they appear in the file

### Requirement: Entry-wise movement
The mode SHALL define `treesit-defun-type-regexp` (or equivalent) so that `beginning-of-defun` and
`end-of-defun` move between `change` entries, and SHALL configure `outline-minor-mode` to treat each
separator/header as a heading.

#### Scenario: Moving to previous entry
- **WHEN** point is inside the second change entry and the user runs `beginning-of-defun`
- **THEN** point moves to the separator line of that entry
