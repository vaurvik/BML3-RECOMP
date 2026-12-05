# TASK-036: Windows AOT installation guide

## Status
Complete.

## Objective
Document a beginner-friendly Windows installation for the Alpha 1.0.0 AOT candidate using the existing build, disc conversion, and launcher scripts.

## Validation
- Checked the original BIN hash and converted a separate ISO copy with the expected hash.
- Extracted `SLPM_626.43` separately with Windows tar and checked its hash.
- Built the pinned translator and AOT Windows runner in a separate WSL framework checkout, reusing locally available third-party dependencies; the complete dependency downloads were not repeated.
- The resulting Windows runner reached 500 bounded frames using Vulkan on the Radeon RX 6600.
- Checked the Windows compiler archive hash, documentation links, and shell/PowerShell example syntax.

## Limits
This does not establish full-game compatibility, compatibility with other disc images, or PlayStation-controller testing. Original game files and local build artifacts are not distributed.
