# wj-static-server

A read-only static file server core. `handle` turns a request into a response over the `std::http` types, with no socket, so it is tested without a network. Folders are mounted under URL prefixes; a request never reaches a file outside its mount.

- Mount table: N folders under URL prefixes (`/`, `/data`, ...); the longest matching prefix wins.
- Confined paths: rejects `..` segments (plain or percent-encoded), relative paths, backslashes and NUL bytes, then resolves the file with symlinks evaluated and re-checks it is still inside the mount. The mount folder itself may be a symlink or a chain of them; it is resolved once when the server is built, and every file must stay below that resolved folder. A symlink that leaves the folder is a 404. The re-check walks the resolved path with the platform's own path logic, so only real separators count: outside Windows a backslash is an ordinary filename character, and a sibling named `site\secret.txt` is not inside `site/`.
- No directory listing. A folder URL ending in `/` serves that folder's `index.html` when it has one, otherwise 404. A folder URL without the trailing slash is a 404, including a mount's own prefix (`/data` is a 404 while `/data/` serves `data/index.html`).
- GET and HEAD serve files; any other method is a 405 with `Allow: GET, HEAD`; anything that does not resolve is a 404.
- A path ending in `/index.html` is answered with a 301 to `./`, so the canonical URL is the folder.
- Files and folders whose name starts with `.` (`.git/config`, `.env`) are refused with 404 unless `with_dotfiles(server, true)` opts in. The rule covers the URL and the resolved path below the mount, so a symlink with a plain name (`visible.txt -> .env`) that reaches a dotfile is refused as well.
- Content-Type from an explicit extension table (`.js` is `text/javascript`); unknown extensions are sniffed as text or binary from the first 512 bytes.
- `Cache-Control` (default `no-store`), `X-Content-Type-Options: nosniff` and a `Content-Security-Policy` on every file response.
- `serve` binds 127.0.0.1 only; `serve_on` refuses any other host.

## API

```windjammer
pub struct Mount { prefix: string, folder: string }
pub struct Roots { mounts: Vec<Mount> }
pub struct StaticServer { roots: Roots, csp: string, cache_control: string, dotfiles: bool }

pub fn mount(prefix: string, folder: string) -> Mount
StaticServer::new(mounts: Vec<Mount>) -> Result<StaticServer, string>
pub fn with_csp(server: StaticServer, csp: string) -> StaticServer
pub fn with_cache_control(server: StaticServer, value: string) -> StaticServer
pub fn with_dotfiles(server: StaticServer, allow: bool) -> StaticServer
pub fn handle(server: StaticServer, req: ServerRequest) -> ServerResponse
pub fn resolve(server: StaticServer, url_path: string) -> Option<string>
pub fn content_type(file: string, bytes: Vec<u8>) -> string
pub fn strict_local() -> string
pub fn strict_local_with_connect(origins: Vec<string>) -> string
pub fn serve(server: StaticServer, port: int) -> Result<(), string>
pub fn serve_on(server: StaticServer, host: string, port: int) -> Result<(), string>
```

- `StaticServer::new` resolves every folder to an absolute path. Errors: `no mounts`, `<folder> is not a folder`, `duplicate mount prefix <p>`, and a prefix that does not start with `/`, ends with `/` (other than `/` itself) or holds `.` or `..` segments.
- `strict_local()` is `default-src 'self'; img-src 'self' data:; media-src 'self'; object-src 'none'`. `strict_local_with_connect(["https://api.example.test"])` appends `; connect-src 'self' https://api.example.test`.
- A response for a file is `ServerResponse::binary`, so read the bytes from `binary_body`.
- Query strings are not part of the path `handle` sees; pass `req.path` without one.

## Example

Serve a site at `/` and a data folder at `/data`:

```windjammer
use wj_static_server::{StaticServer, mount, serve, with_csp, strict_local_with_connect}

fn main() {
    let server = match StaticServer::new([mount("/", "site"), mount("/data", "data")]) {
        Ok(s) => with_csp(s, strict_local_with_connect(["https://api.example.test"])),
        Err(e) => {
            eprintln("serve: ${e}")
            std::process::exit(1)
        },
    }
    println("serving http://127.0.0.1:8080/")
    match serve(server, 8080) {
        Ok(_) => {},
        Err(e) => eprintln("serve: ${e}"),
    }
}
```

A compiled project imports the package as `wj_static_server`.

## Tests

Handler-level tests (no socket) run against the checked-in tree `tests/fixtures/tree`: `site/` (mounted at `/`), `data/` (mounted at `/data`), `secret.txt` outside both, symlinks in `site/` pointing at it, symlinks to dotfiles inside `site/`, and `site/bs.txt`, a link to the sibling `site\secret.txt` that the test creates and removes where a backslash is a filename character.

```bash
wj test --interpret
```

`wj test` has no network grant yet, so a socket-level check is not part of this package's tests; `handle` is pure over the `std::http` types, which is what the tests exercise.

## Limits

- Whole files are read into memory; there is no range request, conditional request (ETag, 304) or compression.
- Not for the public internet: loopback only, no TLS, no listing, no write methods.
- Symlinks are resolved and re-checked against the mount when a request arrives, and the file is read afterwards. A link swapped between that check and the read (time-of-check to time-of-use) can still leave the mount, so serve only folders that no untrusted party can write to.

## Layout

```
src/lib.wj
tests/static_server_test.wj
tests/serving_rules_test.wj
tests/fixtures/tree/
```

## License

MIT OR Apache-2.0
