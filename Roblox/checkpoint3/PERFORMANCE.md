# Checkpoint 3 performance

## What the profiling showed

The earlier 11.9 FPS sample did not isolate a project bottleneck. A background-like Studio run held at 15.0 FPS with the board, without global shadows, without the HUD, and with board visuals hidden. The p95 stayed between 67.9 and 68.2 ms. Bringing Studio forward produced approximately 60 FPS on the same seed. The low rate reproduced on an empty-render control, so it cannot be attributed to mesh count, lighting, or HUD cost.

Roblox MicroProfiler reported substantial CPU sleep across Studio threads. Its GPU scene scopes were small in the captured window. The scopes overlap, so summed CPU sleep is not frame time. In the 12×12 foreground baseline, Stats reported 5.40 ms mean render CPU and 0.60 ms mean render GPU. Scene Analysis found 42 draw calls and 19,401 submitted triangles across render passes, including UI and sky. The campaign LocalScript accounted for approximately 182 KiB of the measured script VM. These observations do not establish a GPU or script-bound 12×12 frame. See Roblox’s [Profiling and performance guide](https://create.roblox.com/docs/performance-optimization/identify).

Source review found avoidable work outside that frame limit: full overlay reconstruction on hover, territory scans on orders that do not change ownership, off-camera grass and river detail replicated to each client, and a full board rebuild on same-seed restart or restore.

## Changes

- Keep the imported terrain, major landmarks, units, and buildings. Reuse the same MeshPart templates and the existing automatic mesh detail setting.
- Draw small grass, glints, and reeds on the client near the center of the board view. Pool those MeshParts, use an edge margin and separate show/hide distances, and skip visibility scans while the camera is stationary.
- Keep global lighting and major silhouette shadows. Remove the small hill prop shadow pass. Minor detail remains noncolliding, nonqueryable, and shadowless.
- Reuse movement, group, and attack overlay Parts. Cursor motion updates the path or target instead of rebuilding the full move range. Reuse the raycast filter and skip stationary hover reads.
- Restarting or restoring the same map reuses tiles and terrain. Refresh units and settlements from the accepted state. For regular orders, recompute only borders touching a changed owner and skip unchanged unit badge and ownership writes.

## Desktop comparison

Roblox Studio 0.749, seed 1811, 502.4×520.8 logical viewport, Automatic quality, opening camera at Sarai. Each sample used 2 seconds of warm-up and approximately 5 seconds of RenderStepped timing, without screenshot capture. The before measurements came from the backup build, the after measurements from the optimized build. Studio ran at its approximately 60 FPS foreground ceiling in this comparison.

| Map | Average FPS before → after | p95 frame ms before → after | 3D objects before → after | Draw calls before → after | Submitted triangles before → after |
| --- | --- | --- | --- | --- | --- |
| 12×12 | 60.01 → 59.99 | 17.82 → 17.79 | 324 → 296 | 42 → 42 | 19,401 → 19,401 |
| 14×14 | 60.00 → 60.00 | 17.78 → 17.81 | 420 → 375 | 41 → 41 | 25,426 → 25,426 |
| 16×16 | 60.01 → 60.01 | 17.73 → 17.73 | 522 → 461 | 35 → 35 | 21,563 → 21,563 |

3D object counts include non-mesh 3D instances. The opening view retains its submitted triangle and draw-call counts. Culling reduced off-camera scene objects by 28, 45, and 61, respectively. The frame-rate delta at the Studio ceiling is negligible.

| Map | Graphics mesh memory MB before → after | Total Studio-session memory MB before → after |
| --- | --- | --- |
| 12×12 | 2.10 → 2.10 | 1,428.55 → 2,422.89 |
| 14×14 | 2.10 → 2.11 | 1,455.64 → 2,413.66 |
| 16×16 | 2.10 → 2.10 | 1,466.03 → 2,419.34 |

These are client Stats counters, not GPU VRAM or fresh-process memory baselines. Total memory varied substantially across Studio processes and increased in the observed after session. Graphics texture memory remained 17.31 MB in all six foreground samples. The measurements do not demonstrate a total memory saving. A clean-machine process memory comparison and device testing remain open.

## Reproduce

Open the place in Studio Play, start the chosen size and seed, leave the camera at Sarai, and focus the viewport. In the Studio Client command context, execute `ProfileCampaign.luau` as a function and call the returned function with `false` for the standard sample or `true` to run the shadow, HUD, and board controls. The harness reports frames, render timing, memory categories, and Scene Analysis totals. Run without recording and check the viewport and pacing state before comparing. Use Roblox MicroProfiler separately for CPU and GPU scopes.

Studio sustained about 60 FPS in the tested opening views. Standalone Roblox client performance remains unverified. This local place has no published experience entry point for a standalone client run.
