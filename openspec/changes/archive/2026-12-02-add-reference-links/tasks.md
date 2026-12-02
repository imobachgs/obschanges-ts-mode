## 1. URL resolution

- [x] 1.1 Add `defgroup obschanges` and the `obschanges-ts-mode-reference-urls` `defcustom`
      (alist of prefix to template string or function, default nil)
- [x] 1.2 Add the defaults constant for `bsc`, `boo`, `jsc`, `gh` and `CVE`
- [x] 1.3 Implement `obschanges-ts-mode-reference-url` (prefix extraction, user-then-default
      lookup, `{id}` substitution, function call guarded with `condition-case`)

## 2. Clickable references

- [x] 2.1 Replace the `@link` capture with a font-lock function that applies the `link` face and
      adds `help-echo`, `mouse-face`, `follow-link` and `keymap` when a URL resolves
- [x] 2.2 Add the `keymap`, `help-echo`, `mouse-face` and `follow-link` properties to
      `font-lock-extra-managed-props`
- [x] 2.3 Implement the click/`RET` handlers calling `browse-url`

## 3. Follow command

- [x] 3.1 Implement `obschanges-ts-mode-follow-reference` (node at point, `user-error` otherwise)
- [x] 3.2 Add `obschanges-ts-mode-map` with `C-c C-o`

## 4. Tests and docs

- [x] 4.1 Add ERT tests for resolution: template, function, override, unknown prefix, each default,
      a function returning nil
- [x] 4.2 Add ERT tests for text properties (clickable vs. inert), the click handler and the
      command (stub `browse-url`), `user-error` off-reference, the disabled `reference` feature,
      and refontification after editing a reference
- [x] 4.3 Document the option, the defaults and the key bindings in `README.md` with a
      customization example
- [x] 4.4 Run the ERT suite against a built grammar and byte-compile with warnings as errors
