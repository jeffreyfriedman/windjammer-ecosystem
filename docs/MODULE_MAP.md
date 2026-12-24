# Module map

## Layers (dependencies point down only)

1. `apps/<name>/src/main.wj`: composition root. Wires adapters to domain. May use anything below.
2. `apps/<name>/src/adapters/`: CLI, HTTP, DB and filesystem boundary. May use `domain/` and `std::*`.
3. `apps/<name>/src/domain/`: business rules in pure Windjammer. May use packages and `std::strings`/collections only; no IO.
4. `packages/<name>/src/lib.wj`: reusable library. May use `std::*` and, if declared in its `wj.toml`, other packages. Never apps.

## Packages

| Package | Responsibility | Depends on |
|---|---|---|
| wj-archive | Tar and zip read/write, DEFLATE, CRC-32 | std |
| wj-base64 | Base64 and Basic-auth header helpers | std |
| wj-cache | LRU + TTL cache, Redis protocol codec | std |
| wj-prop | Property-based testing: PCG32, generators, shrinking | std |
| wj-redis | Redis client over std::net TcpStream + in-process test server | std, wj-cache |
| wj-cli-args | argv flags and positionals | std |
| wj-cli-ui | Colour, text width, progress, prompts | std |
| wj-compress | Accept-Encoding negotiation, gzip | std |
| wj-config | Layered config lookup | std |
| wj-cookie | Cookie / Set-Cookie parse and format | std |
| wj-cors | CORS decisions and headers | std |
| wj-cron | Cron expression parse and match | std |
| wj-csv | CSV and TSV parse and write | std |
| wj-decimal | Fixed-point decimals, rounding modes, allocation | std |
| wj-dotenv | `.env` parsing | std |
| wj-duration | Duration parse and format | std |
| wj-event | In-process event bus | std |
| wj-fs-walk | Directory traversal | std |
| wj-glob | Glob matching | std |
| wj-hash | Password hashing | std |
| wj-headers | Security header presets | std |
| wj-http-client | HTTP result helpers and status checks | std |
| wj-inflect | Case conversion, slugs | std |
| wj-json-doc | Order-preserving JSON, Python-compatible output | std |
| wj-json-util | JSON pretty-print and helpers | std |
| wj-jwt | JWT HS256 | std |
| wj-log | Tagged log helpers | std |
| wj-markdown | CommonMark subset to HTML, escaping on by default | std |
| wj-metrics | Counters, gauges, histograms, Prometheus text | std |
| wj-migrate | SQL migration planning and status | std |
| wj-mime | MIME lookup | std |
| wj-multipart | multipart/form-data parse | std |
| wj-oauth | OAuth 2.0 / OIDC: PKCE, requests, ID token validation | std |
| wj-path | Path join and parts | std |
| wj-proc | Process capture, CPU timing, git helpers | std |
| wj-querystring | Query string parse and build | std |
| wj-rate-limit | Fixed-window limiter | std |
| wj-regex | Regex wrapper | std |
| wj-retry | Backoff and retry policy | std |
| wj-router | Route matching | std |
| wj-render-gate | GPU evidence judge: software/GPU verdict from renderer strings and sampler CSV, frame-time budgets | wj-stats |
| wj-semver | Version parse and compare | std |
| wj-sha | SHA-256 hex | std |
| wj-smtp | MIME messages and SMTP planning | std |
| wj-snapshot | Snapshot tests with unified diffs | std |
| wj-sqlite | Read-only SQLite file reader (b-trees, records) | std |
| wj-queue | Job queue: priorities, delays, leases, backoff retries, dead letters | std |
| wj-session | Sessions: timeouts, id rotation, CSRF tokens, session cookies | std |
| wj-sql | Parameterised SQL builder (select, insert, update, delete) | std |
| wj-token-bucket | Token-bucket and sliding-window rate limiters on an injected clock | std |
| wj-circuit-breaker | Closed / open / half-open breaker with failure-rate window and probes | std |
| wj-trace | Spans, trace ids, sampling, `traceparent`, exporter trait | std |
| wj-middleware | Request/response middleware pipeline over `Layer` trait objects | std |
| wj-pagination | Offset and keyset pagination, page strips, `Link` headers | std |
| wj-ini | INI parse, typed getters, edit and write (round-trips) | std, wj-cli-args |
| wj-ulid | Time-sortable ULIDs, monotonic generation, injected clock | std |
| wj-bytesize | Human byte sizes (IEC and SI) and rates, exact integer parse and format | std |
| wj-fuzzy | Edit distance, did-you-mean hints, subsequence picker scoring | std |
| wj-diff | Myers line diff, unified-diff output, strict patch apply | std |
| wj-money | Currency-tagged minor units: checked arithmetic, basis points, exact allocation | std |
| wj-static-server | Confined read-only static file handler, CSP presets, loopback serve | std |
| wj-stats | Mean, median, nearest-rank percentile, standard deviation | std |
| wj-sync | Channels, shared state, pools | std |
| wj-table | Markdown and plain tables, fixed-point numbers | std |
| wj-template | Placeholder rendering | std |
| wj-timefmt | RFC 3339 time | std |
| wj-toml | TOML subset parser | std |
| wj-url | URL parse and join | std |
| wj-uuid | UUID generation and validation | std |
| wj-validate | Field validators | std |
| wj-wav | WAV header parse, PCM/float decode, PCM16 encode | std |
| wj-gltf | GLB node hierarchy, world transforms, mesh bounds from POSITION min/max | std |
| wj-ws | WebSocket frames, messages and handshake | std |
| wj-yaml | YAML to JSON | std |

Rule of thumb: a package that needs another package lists it in its own `wj.toml`; apps list
every package they import (see `docs/COMPILER_WORKAROUNDS.md` for the path-dependency caveat).
Use `rg '^use wj_' packages/*/src` to check actual cross-package imports.
