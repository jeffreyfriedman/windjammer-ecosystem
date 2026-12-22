# wj-diff

Line diff in pure Windjammer: the Myers shortest edit script, unified-diff output, and a strict patch applier.
No capabilities, no I/O: text in, text out.

```windjammer
use wj_diff::apply
use wj_diff::distance
use wj_diff::diff
use wj_diff::unified

fn main() {
    let old = "alpha\nbeta\ngamma\ndelta\n"
    let new = "alpha\nBETA\ngamma\ndelta\nepsilon\n"

    println("changed lines: ${distance(diff(old, new))}")
    let patch = unified(old, new, "old.txt", "new.txt", 1)
    println(patch)
    println("applied matches: ${apply(patch, old).unwrap() == new}")
    println("wrong base rejected: ${apply(patch, "alpha\nzzz\n").is_err()}")
}
```

Output:

```text
changed lines: 3
--- old.txt
+++ new.txt
@@ -1,4 +1,5 @@
 alpha
-beta
+BETA
 gamma
 delta
+epsilon

applied matches: true
wrong base rejected: true
```

## How it behaves

| Call | Effect |
| --- | --- |
| `diff(a, b)` | Shortest edit script as `Vec<Edit>` (`Keep`, `Delete`, `Insert` plus the line) |
| `distance(edits)` | Number of inserted plus deleted lines |
| `unified(a, b, a_name, b_name, context)` | Unified diff with `context` lines around each change; `""` when identical |
| `apply(patch, original)` | Applies a unified diff; every context and deleted line is checked, any mismatch is an `Err` |
| `lines(text)` / `unlines(items)` | The line view the rest uses |

A final newline is implied, so `"a\nb"` and `"a\nb\n"` are the same two lines, and `apply` returns text ending in a
newline. The property `apply(unified(a, b), a) == b` is tested over 200 generated pairs at four context sizes.
