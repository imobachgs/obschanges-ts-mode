## Why

The upstream grammar was renamed from `tree-sitter-susechanges` to `tree-sitter-obschanges`
(https://github.com/imobachgs/tree-sitter-obschanges), as it targets Open Build Service changes
files in general, not only SUSE ones. The Emacs package must follow, or it will keep looking for a
`susechanges` grammar that no longer exists upstream.

## What Changes

- **BREAKING**: rename the package, feature and mode from `susechanges-ts-mode` to
  `obschanges-ts-mode` (files, symbols, mode lighter, tests and README). No alias is kept for the
  old name, since the package has not been published yet.
- **BREAKING**: use the `obschanges` tree-sitter language instead of `susechanges`, and register
  its source as `https://github.com/imobachgs/tree-sitter-obschanges`.
- Update user-facing messages and docs that mention the old names.
- Out of scope: new features. The renamed grammar keeps the same node names, so font-lock and
  navigation rules are unchanged. Its `reference` nodes now accept any tracker prefix; no spec
  change is needed for that.

## Capabilities

### New Capabilities
<!-- None. -->

### Modified Capabilities
- `major-mode`: mode name, parser language name, file association target and grammar source URL
  change from `susechanges` to `obschanges`.

## Impact

- Renamed files: `susechanges-ts-mode.el` → `obschanges-ts-mode.el`, and the test file likewise.
  Users must change `use-package`/`require` to `obschanges-ts-mode` and install the `obschanges`
  grammar (the old `susechanges` library is not reused).
- `syntax-highlighting` and `navigation` specs are unaffected, as they do not mention the names.
- The local checkout directory name is left to the user.
