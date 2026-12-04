# TASK-038: Trace a visible submenu description

## Status
Completed the bounded source-to-screen investigation and isolated English proof of concept. A reusable localization layer and in-game language selector remain future work.

## Findings
The visible submenu description comes from `CDDATA.DIG`, entry 296, subfile type 2, row 0, decoded using the candidate indexed glyph table in entry 405, type 3. Bounded AOT traces observed the relevant compressed sectors and two guest-memory copies of the row. Changing its first glyph in those copies changed only the corresponding first on-screen character. An isolated same-binary Japanese/English comparison rendered “START A NEW GAME!” without visible overflow in the sampled frame. The test used frame-specific diagnostic instrumentation, not a product localization hook. Full evidence and qualifications are in [localization architecture](../LOCALIZATION_ARCHITECTURE.md).

## Validation
- [x] Match the visible Japanese text to a bounded source record and glyph mapping.
- [x] Trace archive-sector reads, EE buffers and the matching in-memory row.
- [x] Compare mutation and unmodified screenshots, and observe a candidate guest renderer.
- [x] Render a short English diagnostic replacement and compare the same binary with Japanese fallback.
- [x] Preserve original files and leave normal launchers and `main` untouched.
- [ ] Trace the actual `MSG.MGC` reader and consumers.
- [ ] Implement a stable resource-level localization layer, translation assets, and safe preference handling.

## Next step
Identify a stable resource lookup and lifetime for the traced row, then design a reversible external-resource replacement with fingerprint checks, line-fit validation and save-state tests. Retain the original Japanese path for unknown or missing entries.
