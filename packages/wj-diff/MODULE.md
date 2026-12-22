# wj-diff

## Purpose
Myers line diff, unified-diff output and strict patch application.

## Inputs / outputs
- In: two texts (or a patch and a base text), a context size.
- Out: edit scripts, unified-diff text, patched text or an error naming the first mismatching patch line.

## Layout
- `src/lib.wj`, `tests/diff_test.wj`, `tests/docs_test.wj`, `examples/patch_roundtrip.wj`.

## Invariants
- `diff` is minimal: `distance` equals the shortest insert-plus-delete script.
- Replaying a script's Keep and Delete lines gives `a`; Keep and Insert lines give `b`.
- `apply(unified(a, b, ..), a) == b` for every context size, with or without a final newline; only identical texts give
  the empty patch.
- Hunk headers and the `\ No newline at end of file` marker have the form `diff -u` gives them.
- `apply` verifies every context and deleted line and each hunk's counts and starts, and never returns partial output.
- No I/O: `[capabilities]` grants only the docs test read of the README and example.
