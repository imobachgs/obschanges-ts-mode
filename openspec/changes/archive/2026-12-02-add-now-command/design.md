## Context

See proposal.md. A `change` node contains a `header` child, which contains a `datetime` node (and
an `author`). The datetime node covers exactly the text to replace, e.g. `Wed Dec  2 07:06:28 UTC
2026`, with a two-space-padded day when it is below 10.

## Goals / Non-Goals

**Goals:**
- A single, locale-independent, undo-friendly replacement of the datetime node text.

**Non-Goals:**
- Parsing or validating the existing datetime, or touching anything but its range.

## Decisions

- **Find the node via the parser**: `treesit-parent-until` from `treesit-node-at` point up to a
  `change` node, then `treesit-search-subtree` for `datetime`. Alternative: regexp search backward
  for the header — rejected because the parser already provides exact ranges.
- **Format**: `(format-time-string "%a %b %e %H:%M:%S UTC %Y" nil t)`, with zone `t` (UTC) and
  `system-time-locale` bound to `"C"` so that `%a` and `%b` are English; `%e` gives the
  space-padded day. The `UTC` text is a literal in the format string.
- **Replacement**: delete the node range and insert the new text in one `save-excursion`, using a
  marker for point so that it keeps its place when it lies after the datetime; when point is inside
  the replaced text it ends at the start of the new datetime. One replacement is one undo unit.
- **Time source**: the command calls `(current-time)` through a small helper so tests can stub it.
- **No default binding** and no prefix argument: the user binds it, e.g. in `use-package`'s `:bind`.
- **Interaction with the reparse**: the parser is updated incrementally by Emacs after the edit,
  so no explicit reparse is needed.

## Risks / Trade-offs

- [Point in an old entry updates the wrong one] → Documented: the entry containing point is
  updated; outside an entry an error is raised.
- [Entry with a malformed header has no `datetime` node] → `user-error` instead of guessing.
