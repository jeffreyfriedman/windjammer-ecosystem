# Compiler finding repros
Each finding in [../README.md](../README.md) has a minimal repro here. The sources are kept as text, not as packages, so no test file sits outside `apps/` and `packages/` (`scripts/check-orphan-tests.sh`). To run one, copy the two files into a new package directory with a `wj.toml` that has `[package]` (name, version, edition = "2025") and `[lib]`, then run `wj test --interpret` (or `wj test` for the compiled backend).
Status with `wj` 0.50.0+bfb664b0da: every repro below passes interpreted except `db_sqlite_url_capability`, which fails with `capability denied: fs.write(./sqlite:/...)`. The compiled backend was not re-run for this catalog.

## coalesce_result_parse

`src/lib.wj`

```wj
/// `??` on a Result compiles to unwrap_or_else(|| ..) which expects a closure of one argument.
pub fn size_of(text: string) -> int {
    text.parse::<int>() ?? -1
}
```

`tests/s_test.wj`

```wj
use crate::size_of

fn test_size() {
    assert_eq(size_of("12"), 12)
    assert_eq(size_of("x"), -1)
}
```

## db_sqlite_url_capability

`src/lib.wj`

```wj
pub fn one() -> int { 1 }
```

`tests/url_test.wj`

```wj
// `db.connect("sqlite:<absolute path>")` is the documented URL form. With an explicit [capabilities] grant the check sees
// `./sqlite:/private/var/...` (the scheme is read as part of a relative path) and refuses a database in the test scratch
// directory that the plain path opens without trouble.
use std::db
use std::env

@test
fn test_sqlite_url_in_the_scratch_directory() {
    let path = env.temp_dir() + "/url-capability.db"
    let by_path = db.connect(path + "?mode=rwc")
    assert(by_path.is_ok(), "plain path works")
    let by_url = db.connect("sqlite:" + path + "?mode=rwc")
    assert(by_url.is_ok(), "sqlite: URL form is refused")
}
```

## env_temp_dir_missing_in_runtime

`src/lib.wj`

```wj
use std::env

/// `env.temp_dir()` is declared in std and works interpreted; the compiled runtime's env module has no `temp_dir` (E0425).
pub fn scratch(name: string) -> string {
    env.temp_dir() + "/" + name
}
```

`tests/s_test.wj`

```wj
use crate::scratch

fn test_scratch() {
    assert(scratch("x").ends_with("/x"), "path")
}
```

## float_exponent_literal_f32

`src/lib.wj`

```wj
pub fn is_huge(x: float) -> bool {
    x > 1.0e300
}

pub fn check() -> bool {
    is_huge(1.0e300 * 10.0)
}
```

`tests/c_test.wj`

```wj
use crate::check

fn test_check() {
    assert(check(), "huge")
}
```

## fn_param_call_adaptation

`src/lib.wj`

```wj
pub struct Queue {
    items: Vec<string>,
}

pub fn new_queue(items: Vec<string>) -> Queue {
    Queue { items: items }
}

impl Queue {
    pub fn take(self) -> string {
        if self.items.len() == 0 {
            return ""
        }
        self.items.remove(0)
    }
}

/// A function with a function-typed parameter. Call sites that pass a closure here get their other arguments
/// wrong: the literal bounds are typed i32 (E0308 expected i64) and a queue held in an immutable local is not borrowed `&mut`.
pub fn within(lo: int, hi: int, accept: fn(int) -> bool) -> bool {
    accept(lo) && accept(hi)
}

pub fn drain_while(q: Queue, limit: int, keep: fn(string) -> bool) -> int {
    let mut n = 0
    while n < limit {
        if !keep(q.take()) {
            return n
        }
        n = n + 1
    }
    n
}
```

`tests/f_test.wj`

```wj
use crate::drain_while
use crate::new_queue
use crate::within

fn test_within() {
    assert(within(1, 9, |n| n > 0), "bounds")
}

fn test_drain() {
    let mut q = new_queue(["a", "b", "stop"])
    assert_eq(drain_while(q, 10, |s| s != "stop"), 2)
}
```

## literal_list_to_vec_param

`src/lib.wj`

```wj
pub struct Request {
    pub scopes: Vec<string>,
    pub extra: Vec<(string, string)>,
}

pub fn scope_count(r: Request) -> int {
    r.scopes.len() as int
}

pub fn pair_count(pairs: Vec<(string, string)>) -> int {
    pairs.len() as int
}

pub fn demo() -> int {
    let r = Request { scopes: ["openid", "email"], extra: [("prompt", "consent")] }
    scope_count(r) + pair_count([("a", "b")])
}
```

`tests/d_test.wj`

```wj
use crate::demo

fn test_demo() {
    assert_eq(demo(), 3)
}
```

## map_loop_key_assigned

`src/lib.wj`

```wj
use std::collections::HashMap

/// `k` is borrowed while iterating a HashMap field; assigning it to a `string` local needs a copy (E0308).
pub struct Table {
    entries: HashMap<string, int>,
}

pub fn new_table() -> Table {
    Table { entries: HashMap::new() }
}

impl Table {
    pub fn put(self, key: string, n: int) {
        self.entries.insert(key, n)
    }

    pub fn smallest(self) -> string {
        let mut best = ""
        let mut best_n = -1
        for (k, n) in self.entries {
            if best_n < 0 || n < best_n {
                best = k
                best_n = n
            }
        }
        best
    }
}
```

`tests/t_test.wj`

```wj
use crate::new_table

fn test_smallest() {
    let mut t = new_table()
    t.put("a", 3)
    t.put("b", 1)
    assert_eq(t.smallest(), "b")
}
```

## parenthesised_sum_cast

`src/lib.wj`

```wj
/// `(after + len + 1) as usize` inside an index loses its parentheses: the cast lands on `len` alone (E0308 / E0277).
pub fn byte_after(buf: Vec<u8>, after: int, len: int) -> int {
    if buf[(after + len) as usize] == 13 && buf[(after + len + 1) as usize] == 10 {
        return 1
    }
    0
}
```

`tests/p_test.wj`

```wj
use crate::byte_after

fn test_after() {
    let mut b: Vec<u8> = Vec::new()
    b.push(97)
    b.push(13)
    b.push(10)
    assert_eq(byte_after(b, 0, 1), 1)
}
```

## partial_move_then_whole_use

`src/lib.wj`

```wj
pub struct Token {
    pub access: string,
    pub refresh: string?,
    pub lifetime: int,
}

fn deadline(t: Token, now: int) -> int {
    now + t.lifetime
}

/// A field is consumed (`unwrap_or`), then the whole struct is passed on (E0382 "borrow of partially moved value").
pub fn describe(t: Token) -> string {
    let refresh = t.refresh.unwrap_or("none")
    let at = deadline(t, 100)
    "${refresh}:${at}"
}
```

`tests/d_test.wj`

```wj
use crate::Token
use crate::describe

fn test_describe() {
    let t = Token { access: "a", refresh: Some("r"), lifetime: 5 }
    assert_eq(describe(t), "r:105")
}
```

## runtime_feature_from_tests_only

`src/lib.wj`

```wj
pub fn one() -> int { 1 }
```

`tests/db_test.wj`

```wj
// The runtime feature groups are decided from the library's generated Rust; a test file that is the only user of
// `std::db` gets `use windjammer_runtime::db;` with the `db` feature left out (E0432 "configured out").
use crate::one
use std::db

fn test_in_memory_database() {
    let conn = match db.connect(":memory:") {
        Ok(c) => c,
        Err(e) => return assert(false, e),
    }
    assert_eq(one(), 1)
    conn.close()
}
```

## try_then_method_in_struct_literal

`src/lib.wj`

```wj
pub struct Summary {
    pub name: string,
    pub count: int,
}

fn items(n: int) -> Result<Vec<int>, string> {
    if n < 0 {
        return Err("negative")
    }
    let mut v: Vec<int> = Vec::new()
    let mut i = 0
    while i < n {
        v.push(i)
        i = i + 1
    }
    Ok(v)
}

/// `items(n)?.len() as int` as a struct field: the interpreter reports `a Result has no method __opt_chain`.
pub fn summarize(n: int) -> Result<Summary, string> {
    Ok(Summary { name: "x", count: items(n)?.len() as int })
}
```

`tests/s_test.wj`

```wj
use crate::summarize

fn test_summarize() {
    match summarize(3) {
        Ok(s) => assert_eq(s.count, 3),
        Err(e) => assert(false, e),
    }
}
```

## tuple_literal_match_arm

`src/lib.wj`

```wj
pub fn parsed(ok: bool) -> Result<(int, string), string> {
    if ok {
        return Ok((7, "seven"))
    }
    Err("no")
}

/// The Err arm's tuple literal is typed (i32, &str) and clashes with the Ok arm's (i64, String).
pub fn code(ok: bool) -> int {
    let pair = match parsed(ok) {
        Ok(p) => p,
        Err(_) => (0, ""),
    }
    pair.0
}
```

`tests/c_test.wj`

```wj
use crate::code

fn test_code() {
    assert_eq(code(true), 7)
    assert_eq(code(false), 0)
}
```

## vec_contains_ref_dropped

`src/lib.wj`

```wj
/// `picked.contains(&i)` with a local `i`: the generated call has lost the `&` (E0308 "expected `&i64`, found `i64`").
pub fn has_duplicate(items: Vec<int>) -> bool {
    let mut picked: Vec<int> = Vec::new()
    for i in items {
        if picked.contains(&i) {
            return true
        }
        picked.push(i)
    }
    false
}
```

`tests/d_test.wj`

```wj
use crate::has_duplicate

fn test_dup() {
    assert(has_duplicate([1, 2, 1]), "duplicate")
    assert(!has_duplicate([1, 2, 3]), "none")
}
```
