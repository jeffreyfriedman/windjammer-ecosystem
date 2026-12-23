# wj-render-gate

One judge for "did a GPU draw this?". A capture harness writes an evidence record; a job wrapper samples `nvidia-smi` into a CSV while the frames are measured. The judge reads both and gives one verdict:

| Verdict | Meaning | `require = "gpu"` | `require = "any"` |
|---|---|---|---|
| `gpu` | renderer strings name the GPU `nvidia-smi` reports, and it shows load in the window | pass | pass |
| `software` | a string names SwiftShader, llvmpipe, lavapipe, softpipe, WARP or the Basic Render Driver, or `device_type` is `cpu` | fail | pass, labelled `software_rendered` |
| `gpu-idle` | strings name the GPU, but it was not busy during the window | fail | pass, labelled `unverified` |
| `unknown` | empty or unrecognized strings, no CSV, or a CSV that does not cover the window | fail | pass, labelled `unverified` |

Frame times use the first 60 frames as warm-up and need at least 600 measured frames. Percentiles are nearest rank (`wj_stats::percentile`). A budget such as `p95 <= 16.7 ms` is judged only on a `gpu` verdict; otherwise the line reads `not judged: <verdict>`.

```
sampler (run by the job wrapper, TZ=UTC):
  nvidia-smi --query-gpu=timestamp,name,utilization.gpu,memory.used,power.draw --format=csv,noheader,nounits -lms 100 > smi.csv
judge:
  wj run --interpret --allow fs.read --allow console --allow process --allow env.read bin/judge.wj render-evidence.json smi.csv \
      --api webgl2 --budget spawn-1280x720:0.95:16.7
```

In code:

```
let rec = parse(text)?                       // render-evidence.json
let report = judge(rec, smi_csv, budgets, "") // "" accepts any api
println(text(report))
```

Run the tests with `cd packages/wj-render-gate && wj test --interpret`.
