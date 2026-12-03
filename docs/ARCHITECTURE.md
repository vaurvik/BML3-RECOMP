# Architecture

## Current state

No game, recompiler, or runtime architecture has been determined or implemented. Disc format, executable architecture, engine systems and hardware usage remain unknown. All phase descriptions are investigation goals, not findings.

## Working constraints

Keep original files immutable and extracted proprietary material out of Git. Record evidence and confidence for each finding. Use Rust as the provisional primary implementation language per project instructions; reassess based on evidence. Target PC first and consider ARM/Linux handheld constraints without asserting feasibility. Choose static, dynamic, manual or hybrid approaches only after executable and dependency analysis. Separate platform-independent logic from platform-specific behavior when implementation is justified.

See [decisions](DECISIONS.md), [analysis](INITIAL_ANALYSIS.md), and [roadmap](ROADMAP.md).
