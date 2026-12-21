# wj-gpu

A headless GPU package for Windjammer: device, buffers, textures, pipelines, passes and readback behind
one `Device`. It is pure Windjammer over the surface `rust/wj_gpu.wji`; the Rust runtime (device, fake
backend, real wgpu backend) lives in the compiler repo at `crates/wj-gpu-runtime`.

## Behavior worth knowing

- Software adapters (llvmpipe, lavapipe, SwiftShader, WARP, any CPU-type device) are refused with a
  message naming the adapter; hardware is preferred, discrete first.
- Texture readback returns tight rows. The GPU's 256-byte row padding is stripped for you.
- A released handle is an error, never another resource's data.

The gates run in the compiler repo (`cargo test -p wj_gpu --no-default-features`); see `VERIFY.md`.
