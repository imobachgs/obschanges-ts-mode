# reference-links Specification

## Purpose

Turn references such as `bsc#12345` into links that open the matching tracker URL, using a
user-configurable mapping from prefix to URL template or function.

## Requirements

### Requirement: Reference URL mapping
The package SHALL provide a user option `obschanges-ts-mode-reference-urls`, an alist from a
reference prefix (the text before `#`, or `CVE` for CVE identifiers) to a URL template string or a
function. A template SHALL have its `{id}` placeholder replaced by the text after the `#`. A
function SHALL be called with the full reference text and SHALL return a URL string, or nil when
no link is wanted. Entries in the option SHALL take precedence over built-in defaults.

#### Scenario: Template mapping
- **WHEN** the option maps `"abc"` to `"https://tracker.example/{id}"` and the reference is
  `abc#111`
- **THEN** the resolved URL is `https://tracker.example/111`

#### Scenario: Function mapping
- **WHEN** the option maps `"abc"` to a function and the reference is `abc#111`
- **THEN** the function is called with `"abc#111"` and its result is the resolved URL

#### Scenario: User entry overrides default
- **WHEN** the option maps `"bsc"` to a custom template
- **THEN** `bsc#12345` resolves with the custom template instead of the built-in one

#### Scenario: Unknown prefix
- **WHEN** a reference has a prefix with no mapping, or its function returns nil
- **THEN** no URL is resolved and no error is raised

### Requirement: Default mappings
Without any user configuration, the package SHALL resolve `bsc#N` to
`https://bugzilla.suse.com/show_bug.cgi?id=N`, `boo#N` to
`https://bugzilla.opensuse.org/show_bug.cgi?id=N`, `jsc#KEY-N` to
`https://jira.suse.com/browse/KEY-N`, `gh#owner/repo#N` to
`https://github.com/owner/repo/issues/N`, and `CVE-YYYY-NNNN` to
`https://www.cve.org/CVERecord?id=CVE-YYYY-NNNN`.

#### Scenario: Default bugzilla link
- **WHEN** the reference is `bsc#12345` and the user has not customized the option
- **THEN** the resolved URL is `https://bugzilla.suse.com/show_bug.cgi?id=12345`

#### Scenario: Default GitHub link
- **WHEN** the reference is `gh#agama-project/agama#42`
- **THEN** the resolved URL is `https://github.com/agama-project/agama/issues/42`

### Requirement: Clickable references
References with a resolved URL SHALL be clickable in the buffer: `mouse-1` and `mouse-2` clicks and
`RET` on the reference SHALL open the URL with `browse-url`, the mouse pointer SHALL be
highlighted over it, and the URL SHALL be shown as help text. References without a resolved URL
SHALL keep their highlighting but SHALL NOT be clickable.

#### Scenario: Clicking a reference
- **WHEN** the user clicks `bsc#12345` with `mouse-2`
- **THEN** `browse-url` is called with `https://bugzilla.suse.com/show_bug.cgi?id=12345`

#### Scenario: Unmapped reference is inert
- **WHEN** the user presses `RET` on a reference whose prefix has no mapping
- **THEN** no URL is opened and the key keeps its normal behaviour

#### Scenario: Links follow the reference feature
- **WHEN** the `reference` font-lock feature is disabled
- **THEN** references are neither highlighted nor clickable

### Requirement: Follow reference at point
The package SHALL provide an interactive command `obschanges-ts-mode-follow-reference`, bound to
`C-c C-o` in the mode map, that opens the URL of the reference at point with `browse-url`. When
point is not on a reference with a resolved URL, it SHALL signal a `user-error` saying so.

#### Scenario: Following from the keyboard
- **WHEN** point is inside `bsc#12345` and the user presses `C-c C-o`
- **THEN** `browse-url` is called with the URL of that reference

#### Scenario: Not on a reference
- **WHEN** point is on ordinary text and the user runs the command
- **THEN** a `user-error` is signalled and nothing is opened

### Requirement: Links track edits
Links SHALL be recomputed when the text or the option changes, so that an edited reference
resolves from its new text and a text that is no longer a reference is no longer clickable.

#### Scenario: Editing a reference
- **WHEN** the user changes `bsc#12345` to `bsc#54321`
- **THEN** following the reference opens the URL for `54321`
