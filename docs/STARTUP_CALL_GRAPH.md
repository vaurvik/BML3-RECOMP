# Startup call graph

Static direct transfers observed in the R5900 Ghidra 12.2 project and checked against ELF words where noted in [startup analysis](STARTUP_ANALYSIS.md). Arrows do not establish runtime execution or successful calls. Names on syscall stubs are descriptive PS2SDK service identifications, not verified original symbols. Delay slots and conditional branches apply.

```mermaid
flowchart TD
 E["ELF entry 00100008"] -->|"JAL 00100198"| I["00111f68: startup call sequence"]
 I -->|"JAL 00111f70"| S["00111d40: two service requests"]
 S -->|"JAL 00111d5c and 00111d6c"| C["001090a0: CreateSema stub / 0x40"]
 S -. "stores returned v0" .-> V["002b1390 and 002b1394"]
 P["0011d5e0: caller"] -->|"JAL 0011d5fc"| A["0011e428: conditional wait path"]
 P -->|"JAL 0011d608"| X["0011d8d8: unknown"]
 P -->|"JAL 0011d614"| R["0011e4a8: conditional signal path"]
 V -. "002b1390 read" .-> A
 V -. "002b1390 read" .-> R
 A -->|"JAL 0011e438"| T["00108f90: GetThreadId stub / 0x2f"]
 A -->|"conditional JAL 0011e470"| W["001090e0: WaitSema stub / 0x44"]
 R -->|"conditional J 0011e4e0"| G["001090c0: SignalSema stub / 0x42"]
```

The wait/signal paths' relation to the initialization path is through static shared storage; its runtime initialization and kernel return values are not observed. Omitted callers and callees are not asserted absent.
