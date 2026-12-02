## Why

References such as `bsc#12345` or `gh#owner/repo#42` are only highlighted today. Following one
means copying the id and building the tracker URL by hand. Because the grammar accepts arbitrary
prefixes (private OBS instances define their own trackers), the prefix-to-URL mapping must be
configurable instead of hard-coded.

## What Changes

- Turn `reference` nodes into clickable links: `mouse-1`/`mouse-2` and `RET` on a reference open
  its URL with `browse-url`, and the URL is shown as `help-echo`.
- Add a command `obschanges-ts-mode-follow-reference` for the reference at point, bound to
  `C-c C-o` in the mode map.
- Add a user option `obschanges-ts-mode-reference-urls`, an alist from prefix to either a URL
  template (with `{id}`) or a function that receives the full reference text and returns a URL or
  nil. User entries take precedence over built-in defaults.
- Ship defaults for `bsc`, `boo`, `jsc`, `gh` and `CVE`. `bnc` and `fate` are left out (their
  trackers are retired) but can be added by users.
- Out of scope: validating that a URL exists, fetching ticket titles, URL-encoding of ids, and
  per-buffer overrides beyond normal buffer-local use of the option.

## Capabilities

### New Capabilities
- `reference-links`: resolving references to URLs through user-configurable mappings, and making
  them clickable and followable.

### Modified Capabilities
<!-- None: existing `syntax-highlighting` requirements (face on references) are unchanged. -->

## Impact

- `obschanges-ts-mode.el` gains a `defgroup`/`defcustom`, a linkify font-lock function, a keymap
  and the follow command; `browse-url` is the only new runtime dependency (built in).
- Tests and README are extended. No grammar changes are needed.
- Turning off the `reference` font-lock feature also turns off the links.
