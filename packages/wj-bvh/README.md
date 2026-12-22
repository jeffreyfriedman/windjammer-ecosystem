# wj-bvh

A flat-array bounding volume hierarchy over plain triangles, with two query ports (`RayQuery`, `SpatialQuery`), two builders that write one layout, and a conformance suite any adapter can run. Pure Windjammer, no I/O, no dependencies. The traversal and the midpoint builder are extracted from an internal editor's CPU path tracer.

```windjammer
use wj_bvh

let tris = [tri(vec3(0.0, 0.0, 0.0), vec3(2.0, 0.0, 0.0), vec3(0.0, 2.0, 0.0))]
let bvh = build_bvh(tris, Builder::Midpoint, DEFAULT_LEAF_SIZE)

let hit = bvh.closest_hit(new_ray(vec3(0.25, 0.25, 1.0), vec3(0.0, 0.0, -1.0)))
// hit.id == 0, hit.t == 1.0
let near = bvh.nearest(vec3(5.0, 0.0, 0.0))
```

A primitive's id is its index in the array given to `build_bvh`. The package defines its own `Vec3`; it takes no mesh types.

## Layout (`LAYOUT_VERSION` = 1)

`CpuBvh` holds two flat arrays.

- `nodes: Vec<Node>`, depth first: the root is node 0, and a node's left child is the next index (its whole left subtree comes before its right child). A `Node` is `bmin`, `bmax`, `left`, `right`, `start`, `count`.
  - Internal node: `count` 0, `left` and `right` are node indices, `start` is the first slot of its range.
  - Leaf: `count` > 0, `left` and `right` are -1, and it owns `prim_indices[start .. start + count]`.
- `prim_indices: Vec<int>`: a permutation of the primitive ids. Leaf ranges tile it in node order.

`node_ints()` (four ints per node: left, right, start, count) and `node_bounds()` (six floats per node: bmin xyz, bmax xyz) export the arrays as plain numbers for upload or comparison. `validate()` checks the invariants.

Versioning: `LAYOUT_VERSION` changes whenever a field, the node order, or the meaning of `prim_indices` changes. A consumer that stores or uploads the arrays should store the version beside them and refuse a mismatch. Both builders write the same layout, so a consumer cannot tell them apart.

## Builders

`build_bvh(tris, builder, leaf_size)`; `leaf_size` (at least 1) is the largest count a node keeps as a leaf.

- `Builder::Midpoint` is the golden builder: the axis is the longest centroid extent (x unless y is longer than x and at least as long as z, or z is longer than both), the split is the midpoint of the centroid extent, centroids strictly below it go left, the rest go right, and each side keeps its input order. If one side would be empty, the range is cut in half in its current order. The result is deterministic and is pinned by a golden node-array test.
- `Builder::BinnedSah`: the same axis, 16 equal bins over the centroid extent, the cut with the lowest `left area * left count + right area * right count` (lowest cut on a tie), the same stable partition and the same fallback.

## Ports

`RayQuery`: `closest_hit(ray)`, `any_hit(ray)`, `closest_hit_batch(rays)`, `any_hit_batch(rays)`. A ray has `orig`, `dir`, `t_min`, `t_max`; a hit counts when `max(t_min, 0) < t <= t_max` (a hit at `t <= 0` never counts, so a negative `t_min` behaves as 0). `new_ray(orig, dir)` has no limits. A miss has `id` -1. NaN in any input (vertices, rays, boxes, planes) is unsupported: the result is unspecified and `validate()` may be false.

`SpatialQuery`, over the primitives' bounding boxes (closed boxes, touching counts): `aabb(bmin, bmax)`, `sphere(center, radius)`, `nearest(point)` (distance to the box, 0 inside), `frustum(planes)` (a primitive stays unless its box is entirely outside a plane; a point is inside a plane when `n . p + d >= 0`). Id lists come back ascending.

`CpuBvh` is the first adapter of both. Another adapter (GPU, other structure) implements the same traits.

## Tie-break

On equal `t`, the lowest primitive id wins, whatever the traversal order. Traversal therefore visits every node whose entry `t` is `<=` the best `t` so far, not `<`, and a leaf hit replaces the best on equal `t` when its id is lower. This is what makes the answer independent of the builder.

## Conformance suite

`conformance::ray_conformance(adapter)` and `conformance::spatial_conformance(adapter)` take a `Box<dyn RayQuery>` or `Box<dyn SpatialQuery>` built over `conformance_tris()` with `conformance_leaf_size()` and assert the expected answers, including the tie. A failure is an assertion failure. The tests run both on `CpuBvh` for both builders.

## Parity note

The suite uses dyadic coordinates, so `t` is exact. Exact equality of `t` (and so of the tie-break) holds only on devices with precise float math. On other devices (fast-math or reduced-precision GPUs) compare `t` within a tolerance and accept either of two ids whose `t` agree within it.

## Future work

Not in this package: LBVH (GPU-friendly build), refit for moving geometry, a two-level BVH (instances), and an octree.

## Layout of the package

```
src/lib.wj          layout, builders, ports, CpuBvh
src/conformance.wj  the adapter conformance suite
tests/bvh_test.wj
```

## License

MIT OR Apache-2.0
