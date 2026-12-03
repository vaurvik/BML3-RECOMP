# Decisions

## DEC-001: Preserve inputs and generated proprietary material

- Date: 2026-12-03
- Context: Original images exist and are irreplaceable project inputs; extracted material may be proprietary.
- Alternatives: Track images or extracted outputs; use ignored local inputs and outputs.
- Decision: Keep `original/` immutable and ignored; ignore `extracted/`, common disc images and generated analysis/build outputs. Track only appropriate documentation and project-owned code.
- Reasoning: Reduces accidental publication and supports reproducible investigation from user-provided inputs.
- Consequences: Git alone cannot reproduce analysis without the user's originals; verify hashes and inspect staged files before every commit.

## DEC-002: Defer implementation architecture

- Date: 2026-12-03
- Context: No executable or engine has been examined.
- Alternatives: Commit now to a recompiler/runtime design; collect evidence first.
- Decision: Keep implementation strategy provisional until format, architecture and dependencies are investigated.
- Reasoning: Avoid building on unsupported assumptions.
- Consequences: Later decisions require recorded evidence and validation; Rust and PC-first remain project preferences, not proof of feasibility.

## DEC-003: Evaluate existing frameworks before choosing an implementation

- Date: 2026-12-03
- Context: The user prioritized reuse; a stripped R5900 ELF and EE synchronization service dependencies are established, while runtime mapping remains uncertain.
- Alternatives: build a new recompiler immediately; adopt Zmbor immediately; evaluate existing frontends and runtimes against the actual ELF.
- Decision: Provisionally prioritize a bounded `ps2-native-recomp` prototype, retaining Zmbor as a comparison and preserving TASK-024; no permanent runtime or language choice is made.
- Reasoning: Its MIT-licensed C++ frontend emitted and compiled this ELF and reached a five-frame headless limit; no graphics or gameplay is established. Zmbor produced substantial unhandled-instruction diagnostics using heuristic boundaries.
- Consequences: Validate both findings, source and dependency licenses, hardware behavior, and a comparison against a reference before adopting or distributing a framework. Rust remains available for isolated components through a deliberately designed C ABI.
