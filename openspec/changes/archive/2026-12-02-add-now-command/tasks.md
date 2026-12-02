## 1. Command

- [x] 1.1 Add a helper that returns the current UTC datetime string in the changes format, with
      `system-time-locale` bound to `"C"`
- [x] 1.2 Implement `obschanges-ts-mode-now`: find the `change` node at point and its `datetime`
      child, replace the text, and preserve point; signal `user-error` otherwise

## 2. Tests and docs

- [x] 2.1 Add ERT tests with a stubbed time: stale header refreshed, single-digit and double-digit
      days, only the entry at point changes, author unchanged, point preserved
- [x] 2.2 Add ERT tests for a non-English locale, `user-error` outside an entry without modifying
      the buffer, and no default key binding
- [x] 2.3 Document the command and a `:bind` example in `README.md`
- [x] 2.4 Run the ERT suite against a built grammar and byte-compile with warnings as errors
