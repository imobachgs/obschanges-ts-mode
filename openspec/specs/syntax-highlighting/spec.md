# syntax-highlighting Specification

## Purpose

Highlight the structure of `.changes` files (separators, dates, authors, bullets and
references) using tree-sitter font-lock and standard Emacs faces.

## Requirements

### Requirement: Node-based font-lock
The mode SHALL define `treesit-font-lock-settings` that highlight grammar nodes using standard
font-lock faces: `separator` and the header `-` as delimiters; `dow`, `month` and `tz` as constants;
`dom`, `time` and `year` as numbers; author `name` and `email` with distinct faces; `bullet` as a
punctuation/keyword face; and `reference` with the `link` face.

#### Scenario: Header highlighting
- **WHEN** a buffer contains `Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>` under a
  separator line
- **THEN** the date/time parts, name and email each carry their assigned face

#### Scenario: Reference highlighting
- **WHEN** an item contains `bsc#12948`, `gh#owner/repo#1`, `jsc#PED-1` or `CVE-2024-12345`
- **THEN** exactly that reference text is fontified as a reference

#### Scenario: Plain text untouched
- **WHEN** an item contains ordinary prose
- **THEN** the prose receives no tree-sitter face

### Requirement: Feature levels
Font-lock rules SHALL be grouped into `treesit-font-lock-feature-list` features (e.g. `delimiter`,
`header`, `reference`) so users can enable or disable them via `treesit-font-lock-level`.

#### Scenario: Reduced level
- **WHEN** the user sets a font-lock level that excludes the `reference` feature
- **THEN** references are not highlighted while enabled features still are
