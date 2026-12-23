# wj-gpu package verify

Written without building. The Rust runtime and every gate moved to the compiler repo, branch
`wj-gpu-runtime`, crate `crates/wj-gpu-runtime` (package `wj_gpu`). Its `VERIFY.md` holds the commands,
expected counts and mutation checks. Run on a build slot (slot2.sh, private target); never bare cargo.

## Here
- `packages/wj-gpu` holds only `wj.toml`, `README.md`, `.gitignore` and the surface `rust/wj_gpu.wji`; no `.rs` file.
  Check: `find packages/wj-gpu -name '*.rs'` prints nothing.
- Not done: `.wj` wrapper modules over the surface (src/); the surface is a draft (handle by value vs `&Handle`
  with the host shim; needs the wire BLOCK W3).
