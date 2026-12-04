# TASK-033: Measure early scene-transition stalls

## Status
Complete for the measured early transition; other transitions require separate evidence.

## Objective and scope
Compare the same startup transition with a cold and learned Windows EE cache, retaining diagnostics and avoiding changes to game timing or synchronization.

## Findings
At frame 359 a fresh cache caused a 21.6-second translation pause, followed by more misses. Frames 300–450 averaged 373.63 ms in the cold run and 16.81 ms with the learned cache; the warmed run had no translation misses through frame 500. Shader, IOP, disc and graphics-thread measurements for that interval did not explain the cold pause. Persisting and seeding the learned cache eliminates this particular measured repeat stall, while first-time code in later scenes can still pause. Resource initialization and decompression have not been independently timed. See [measurements](../SCENE_TRANSITION_PERFORMANCE.md).

The user also reported sustained ship-cutscene slowness. The initial launcher disabled optional VU live compilation; re-enabling the framework's existing VU compiler improved a warm saved ship checkpoint from 43.69 to 17.25 ms/frame (repeat 17.44) and reduced audio stretching. A sampled interpreter comparison reported 1,000 calls without mismatches. The launcher now retains and seeds the tested VU cache. The user reports substantial improvement and return to approximately 60 FPS, but occasional 0–5 second pauses remain; the active log shows new EE entries compiled at several such points. Full-scene correctness remains unverified.

## Acceptance criteria
- [x] Reproduce and measure the same early transition with fresh and learned caches.
- [x] Preserve configurations, logs, CPU profiles and the exact runner revision.
- [x] Make and validate a targeted change without skipping required game work.
- [x] Document the limits of the result and preserve original files.
