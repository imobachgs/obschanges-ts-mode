## 1. Rename files and identifiers

- [x] 1.1 `git mv` `susechanges-ts-mode.el` to `obschanges-ts-mode.el` and the test file likewise
- [x] 1.2 Replace the mode, feature, internal prefixes and lighter in the source file
- [x] 1.3 Switch the parser language to `obschanges` and the source URL to
      `https://github.com/imobachgs/tree-sitter-obschanges`
- [x] 1.4 Update the package header (`URL`, `Keywords`) and the missing-grammar message

## 2. Tests and docs

- [x] 2.1 Update the tests (names, language, URL, `OBSCHANGES_GRAMMAR_DIR`) and add a case for a
      reference with an arbitrary prefix such as `abc#111`
- [x] 2.2 Update `README.md` (names, install command, note about the old grammar library)
- [x] 2.3 Confirm `grep -ri susechanges` finds nothing outside `openspec/changes/archive` and
      `.agent-shell`

## 3. Verify

- [x] 3.1 Build `tree-sitter-obschanges` into a scratch dir and run the ERT suite with
      `OBSCHANGES_GRAMMAR_DIR`
- [x] 3.2 Byte-compile with warnings as errors
