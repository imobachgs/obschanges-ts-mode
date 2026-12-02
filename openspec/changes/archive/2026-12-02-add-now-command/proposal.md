## Why

Every entry in a `.changes` file starts with a header holding a UTC date and time. When someone
keeps editing an entry (for example while preparing a release), the header goes stale and has to
be retyped by hand in a very strict format (`Wed Dec  2 07:06:28 UTC 2026`). A single command that
refreshes it avoids typos and wrong day-of-week or padding.

## What Changes

- Add an interactive command `obschanges-ts-mode-now` that replaces the datetime in the header of
  the entry containing point with the current time, in UTC and in the format used by `.changes`
  files. It is unbound by default so users can pick their own key.
- The author and the rest of the header are left untouched.
- Out of scope: inserting new entries, changing the author, a default key binding, and using a
  timezone other than UTC.

## Capabilities

### New Capabilities
- `entry-timestamp`: refreshing the datetime of a changes entry to the current time.

### Modified Capabilities
<!-- None. -->

## Impact

- `obschanges-ts-mode.el` gains one command (and a small helper); tests and README are extended.
- No new dependencies and no grammar changes.
- Assumptions: "entry at point" means the `change` node containing point; an error is signalled
  elsewhere rather than guessing which entry to update.
