# Startup function inventory

Scope: selected static findings only, target SHA-256 `7d74a69c5dd7841d39f1b92da137031c6c2131208157da25524c5091ff499c2d`. See [startup analysis](STARTUP_ANALYSIS.md) for observations, limitations and validation. `FUN_` names are Ghidra defaults; service names are independently identified from syscall numbers and are not original-symbol claims.

| Address | Ghidra range | Provisional description | Evidence and confidence |
| --- | --- | --- | --- |
| `00100008` | `00100008?001001c7` | ELF entry | Header and Ghidra agree; direct transfer to `00111f68` checked. |
| `00111f68` | `00111f68?00111fa3` | Startup call sequence | Five JAL and one J targets checked from ELF words; semantic roles unknown. |
| `00111d40` | `00111d40?00111d87` | Two CreateSema requests and returned-value stores | Encoded calls and stores checked; arguments and successful kernel returns remain unverified. |
| `001090a0` | `001090a0?001090af` | EE CreateSema stub, syscall `0x40` | Four raw words match; PS2SDK and PCSX2 corroborate the service number. Runtime kernel behavior not observed. |
| `001090c0` | `001090c0?001090cf` | EE SignalSema stub, syscall `0x42` | Four raw words and PS2SDK table agree. |
| `001090e0` | `001090e0?001090ef` | EE WaitSema stub, syscall `0x44` | Four raw words and PS2SDK table agree. |
| `00108f90` | `00108f90?00108f9f` | EE GetThreadId stub, syscall `0x2f` | Four raw words and PS2SDK table agree. |
| `0011e428` | `0011e428?0011e4a3` | Conditional wait / thread-ID comparison | Ghidra references and representative instruction words; likely synchronization guard, exact semantics unknown. |
| `0011e4a8` | `0011e4a8?0011e4f3` | Conditional signal and counter decrement | Ghidra references and representative instruction words; exact semantics unknown. |
| `0011d5e0` | `0011d5e0?0011d633` | Caller surrounding `0011d8d8` with the two paths | Three direct transfers independently checked; target's purpose unknown. |
| `0011d8d8` | Not independently audited | Guarded callee candidate | Direct JAL verified; function boundary and subsystem role need focused investigation. |

All inferred function ranges and reference counts depend on Ghidra autoanalysis. The executable's memory-only ranges and `rom0` conflict remain unresolved.
