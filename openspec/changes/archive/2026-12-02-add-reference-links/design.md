## Context

See proposal.md. Today `reference` nodes only get the `link` face through the `reference` feature in
`obschanges-ts-mode--font-lock-settings`. The grammar exposes a reference as a single node whose
text is `<prefix>#<id>` or `CVE-YYYY-NNNN`; it does not split prefix and id, so the package parses
the text itself.

## Goals / Non-Goals

**Goals:**
- Configurable, testable prefix → URL resolution, decoupled from UI code.
- Links that stay correct while the buffer is edited.

**Non-Goals:**
- Network access, URL validation, ticket title previews.
- Changing the grammar or the `syntax-highlighting` spec.

## Decisions

- **Resolution is a pure function** `obschanges-ts-mode-reference-url (TEXT)` returning a URL or
  nil. It extracts the prefix (text before the first `#`, or `CVE` when TEXT starts with `CVE-`),
  looks it up with `assoc` in `obschanges-ts-mode-reference-urls` and then in a constant of
  defaults. Strings get `{id}` replaced (via `string-replace`); functions are called with TEXT.
  Alternative: one alist holding user entries merged with defaults — rejected because users
  setting the option would then silently drop the defaults.
- **Two variables**: the `defcustom` starts empty (`nil`) and a `defconst` holds defaults; user
  entries are searched first. The `gh` and `CVE` defaults are functions, since a single `{id}`
  cannot express `owner/repo#N` or an id without `#`.
- **Linking happens inside font-lock**: the `reference` rule captures with a function
  (`@obschanges-ts-mode--fontify-reference`) instead of the plain `@link` face. Emacs calls it
  with `(NODE OVERRIDE START END)`; it applies the `link` face with `treesit-fontify-with-override`
  and, when a URL resolves, adds `help-echo`, `mouse-face`, `follow-link` and a `keymap` text
  property. Alternatives: overlays or `button.el` buttons — rejected since font-lock already
  tracks edits and refontification, and needs no cleanup logic; `goto-address`-style regexps —
  rejected as the parser already knows what a reference is.
- **Managed properties**: those properties are added to `font-lock-extra-managed-props` so
  refontification removes stale links when text or the `reference` feature changes.
- **Activation**: the property keymap binds `mouse-1`, `mouse-2` and `RET` to
  `obschanges-ts-mode-follow-reference-at-event`/`...-follow-reference`, which call `browse-url`.
  The mode map binds `C-c C-o` to `obschanges-ts-mode-follow-reference`, which finds the node at
  point with `treesit-node-at`, checks its type is `reference` and raises `user-error` otherwise.
- **No URL-encoding of the id**: the grammar already restricts ids to URL-safe characters.
- **Customization**: a `defgroup obschanges` is added so the option appears in `M-x customize`.

## Risks / Trade-offs

- [Text-property keymap shadows `RET` only on resolvable references] → Unmapped references get no
  keymap, so `RET` keeps its normal behaviour.
- [Font-lock functions run lazily, so links exist only in fontified regions] → Matches visible
  text; tests call `font-lock-ensure`.
- [A mistyped user function raises errors during redisplay] → Wrap the call in
  `condition-case`, treat errors as "no link" and message once.
- [Changing the option does not refresh open buffers] → Document `font-lock-flush`; optionally use
  a `:set` function that flushes `obschanges-ts-mode` buffers.
