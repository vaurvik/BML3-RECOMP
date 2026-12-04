# TASK-037: Identify a first English localization path

## Status
Investigation complete for the bounded early submenu; English rendering and language selection remain pending.

## Objective and evidence
Find a verified text path before implementing a translation. The root `MSG.MGC` contains 197 Shift-JIS-compatible keyed rows, but keys can collide. The tested early submenu did not read its verified sector range through the instrumented disc API. A separate positive control showed the instrumentation can report an ISO descriptor read. Menu layout and texture resources exist, but their relationship to individual labels is unverified. Details and limitations: [localization architecture](../LOCALIZATION_ARCHITECTURE.md).

## Validation
- [x] Inspect real resources and their encoding, structure, offsets and duplicate keys.
- [x] Run a bounded AOT startup probe and a separate read-logger positive control.
- [x] Test the non-destructive inspector and preserve logs and screenshots.
- [ ] Establish an in-game source record, its reader and glyph/rendering path.
- [ ] Render and compare an English slice and original fallback.
- [ ] Add F1 selection and persistence after the translation path is verified.

## Next step
Trace a specific early label through menu resources or find a bounded scene that reads the message file, then capture the guest buffer and its consumer before choosing an interception point.
