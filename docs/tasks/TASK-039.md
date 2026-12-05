# TASK-039: Investigate upstream English patch and safe language switching

Status: investigation complete; integration pending.

- Inspected upstream revision `f18956b36ca57a4a495bc514b909dca731c8bb66` and release v1.2, verified selected original/replacement sector hashes, and compared the known submenu resource. See [localization architecture](../LOCALIZATION_ARCHITECTURE.md).
- The release modifies the main ELF, overlays, text resources, fonts and archives. Original AOT compatibility cannot be assumed. Upstream claims broad translation; it has not been independently tested here.
- A private resource hook renders English, but loading an English state in Japanese mode restored English guest data. Do not ship the hook or F1 switch until state-language compatibility is handled and validated.
- Next: obtain or clarify permission for translation assets if redistribution is contemplated; build a separate AOT runner from the user-supplied patched ELF and disc in isolation; test bounded startup, modified overlays, and state behavior. Keep originals, normal launchers, and `main` untouched.
