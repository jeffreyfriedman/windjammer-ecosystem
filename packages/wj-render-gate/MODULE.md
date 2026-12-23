# wj-render-gate

## Purpose
Decide whether a capture run was drawn by a GPU, from a harness's evidence record and an `nvidia-smi` sample CSV, and label every frame-time number with that verdict.

## Inputs / outputs
- In: a render evidence record (schema 1: renderer strings, device type, measured window, per-case `draw_ms` series), the sampler CSV, optional frame-time budgets and an expected API.
- Out: a `Report` with one verdict (`gpu`, `software`, `gpu-idle`, `unknown`), per-case statistics under the one field the verdict allows (`gpu`, `software_rendered`, `unverified`), budget lines, and `passed`.

## Layout
- `src/classify.wj`: software and GPU renderer strings, card-name binding (`classify`).
- `src/smi.wj`: sampler CSV parse, UTC timestamps, baseline and load check.
- `src/frames.wj`: warm-up discard, 600-frame minimum, statistics, budgets.
- `src/record.wj`: the JSON record. `src/verdict.wj`: `judge`. `src/report.wj`: text report.
- `bin/judge.wj`: command line (`wj run --interpret --allow fs.read --allow console --allow process --allow env.read bin/judge.wj record.json smi.csv`); exit 1 when the record fails its own `require`.
- `tests/judge_test.wj`: fixtures for every verdict row under both `require` values; `tests/readme_test.wj`: the README example.

## Invariants
- `unknown` fails closed: no input turns it into `gpu`.
- A software number never appears under the `gpu` field; budgets are judged only on a `gpu` verdict.
- Fewer than 600 measured frames (after 60 warm-up frames) fails the case.
- Sampler timestamps are read as UTC; the job wrapper runs `nvidia-smi` with `TZ=UTC`.
- The load thresholds (3 samples above the baseline maximum, memory above the baseline maximum, 2 s baseline) and the architecture table are provisional until a calibration run on real cards records them.
- Pure logic: no dependencies beyond `wj-stats`, and no capabilities except in `bin/judge.wj` (`fs.read`, `console`, `process`, `env.read`).
