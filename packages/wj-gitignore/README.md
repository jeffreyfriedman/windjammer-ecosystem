# wj-gitignore

Parse `.gitignore` text and decide whether a path is ignored.

- `parse(text)` returns the rules. Blank lines and `#` comments are dropped. Leading spaces are part of the name; trailing spaces and CR are dropped unless a backslash escapes the space. `\#` and `\!` at the start make the character literal.
- `is_ignored(rules, path, is_dir)` takes a `/`-separated path relative to the ignore file. The last matching rule wins; a path under an ignored directory is ignored and cannot be re-included. `dir/**` matches what is inside `dir`, not `dir` itself.
- `filter_unignored(text, paths)` keeps the files that are not ignored, in input order.

Patterns use `wj-glob`, which has no escape syntax, so `\*` and similar escapes are not supported.

```
cd packages/wj-gitignore && wj test --interpret
```
