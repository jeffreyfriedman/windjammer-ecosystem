# wj-gltf

Read the node hierarchy and bounds of a binary glTF (`.glb`) file in pure Windjammer. Only the JSON chunk is decoded; the BIN chunk is skipped, so no vertex data is read.

- Validates the 12-byte header (magic `glTF`, version 2, total length equal to the byte count) and walks the chunks (JSON required, BIN optional).
- Reads `nodes[]`: name, extras, translation / rotation (quaternion x, y, z, w) / scale or a column-major `matrix`, children, mesh.
- Computes world matrices (parent x T x R x S, or the node's own matrix) and the world-space bounds of every mesh node from the `POSITION` accessor `min` / `max`.
- Bad input returns `Err(string)`: bad magic, wrong version, length mismatch, truncated chunk, missing JSON chunk, invalid JSON, child index out of range, a node with two parents, a cycle, and a `POSITION` accessor without `min` / `max` (never zero bounds). Container and node strictness: the JSON chunk must be first and unique, every chunk length a multiple of 4, a node must not mix `matrix` with translation / rotation / scale, a zero-length quaternion is an error, scene roots must be parentless and unique, and `scene` without `scenes` is an error.

## API

```windjammer
pub fn load_glb(path: string) -> Result<GlbScene, string>
pub fn parse_glb(bytes: Vec<u8>) -> Result<GlbScene, string>
pub fn scene_bounds(scene: GlbScene) -> Result<Bounds, string>
pub fn node_bounds(scene: GlbScene, index: int) -> Result<Bounds, string>
pub fn node_by_name(scene: GlbScene, name: string) -> Option<int>
pub fn world_position(node: GlbNode) -> Vec<float>
pub fn extras_str(node: GlbNode, key: string) -> string?
```

- `GlbScene`: `nodes` (file order), `roots` (node indices of the default scene; every parentless node when the file has no `scenes`), `mesh_bounds` (local POSITION box per mesh).
- `GlbNode`: `index`, `name`, `extras`, `local`, `world`, `children`, `parent` (-1 for none), `mesh` (-1 for none).
- Matrices are 4x4, column-major, 16 floats. `mat_identity`, `mat_mul(a, b)` (apply `b` first), `trs_matrix` and `transform_point` are public.
- `extras` is the node's `extras` object as compact JSON text ("" when absent). A string keeps `GlbNode` a plain value type; `extras_str(node, key)` reads one string member.
- `Bounds` holds `min` and `max`, each three floats. Mesh bounds are the union over a mesh's primitives; node bounds move the eight corners of that box by the node's world matrix, so a rotated parent changes the extents.
- `scene_bounds` is the union over the mesh nodes reachable from the default scene's roots (`GlbScene.roots` and their descendants), so nodes in other scenes or in no scene are ignored; it returns `Err` when no reachable node has a mesh.
- `load_glb` reads the file with `std::fs::read`, so it needs the `fs.read` capability for the path; `parse_glb` takes bytes and needs no capability. `wj.toml` grants `fs.read` on `./tests/fixtures/**` for the `load_glb` tests, which read the small synthetic `tests/fixtures/box.glb`.

## Layout

```
src/lib.wj          implementation (flat crate root)
tests/gltf_test.wj  tests; a small GLB writer built in the test file feeds synthetic scenes
tests/fixtures/    box.glb, a synthetic single-box GLB for the load_glb tests
```
