## Context

See proposal.md. The upstream `tree-sitter-obschanges` grammar was checked against the previous
one: the language name is now `obschanges`, node names and `highlights.scm` are unchanged, and
`reference` nodes accept an arbitrary `<prefix>#<id>` form. The current code, tests and README use
`susechanges` for the package, feature, mode, language and URL.

## Goals / Non-Goals

**Goals:**
- A mechanical, complete rename with no leftover references to the old names outside archived
  history.

**Non-Goals:**
- Backward-compatible aliases or a deprecation period.
- New highlighting or navigation behaviour.

## Decisions

- **No alias for `susechanges-ts-mode`**: nothing has been published, so a shim would only add
  dead code. Alternative: `define-obsolete-function-alias` — rejected for that reason.
- **Rename files with `git mv`** to preserve history, then replace identifiers:
  `susechanges-ts-mode` → `obschanges-ts-mode`, language `susechanges` → `obschanges`, lighter
  `SUSE-Changes` → `OBS-Changes`, internal `susechanges-ts-mode--*` and `susechanges-test--*`
  prefixes likewise.
- **Env var** `SUSECHANGES_GRAMMAR_DIR` becomes `OBSCHANGES_GRAMMAR_DIR` in tests and README.
- **Docs keep describing the format as (open)SUSE/OBS changes files**; only identifiers and URLs
  change. Package header `URL:` and `Keywords:` are updated accordingly.
- **Archived changes and `.agent-shell/` transcripts are left untouched** as history.
- **Verification**: rebuild the new grammar into a scratch directory and run the ERT suite and
  byte-compilation; a final `grep -ri susechanges` outside the archive must be empty.

## Risks / Trade-offs

- [Users with the old grammar installed get a missing-grammar message] → The message names the
  `obschanges` grammar and the install command.
- [A stale `libtree-sitter-susechanges` stays in users' grammar dir] → Harmless; mentioned in the
  README.
