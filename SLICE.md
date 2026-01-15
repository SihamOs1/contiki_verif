# Packetbuf Verification Slice (Contiki) — SLICE.md
## 1) Purpose
This repository contains a verification-oriented slice of Contiki's `packetbuf` module. The goal is to progressively build a self-contained version of the code that can be analyzed with Frama-C (EVA/WP), by importing only the dependencies required by the chosen slice and verification objective.
## 2) Verification objective (freeze for this iteration)
### Objective O1 — Functional consistency + memory safety (first iteration)
Prove, under explicit preconditions, that the selected `packetbuf` API:
- never reads/writes outside the internal buffer of size `PACKETBUF_SIZE`,
- maintains consistent length/pointer relationships (header/data/total),
- copies and shifts bytes correctly when building/extracting packets.
Notes:
- Security properties (confidentiality / no unintended disclosure) will be addressed in a later iteration after O1 is stable.
## 3) Slice boundary
### In-scope (functions to analyze/verify in this iteration)
Core buffer management:
- `packetbuf_clear`
- `packetbuf_copyfrom`
- `packetbuf_copyto`
- `packetbuf_hdralloc`
- `packetbuf_hdrreduce`
- `packetbuf_set_datalen`
- `packetbuf_dataptr`
- `packetbuf_hdrptr`
- `packetbuf_datalen`
- `packetbuf_hdrlen`
- `packetbuf_totlen`
- `packetbuf_remaininglen`
Metadata (optional in this iteration; enable if included in current slice):
- `packetbuf_attr_clear`
- `packetbuf_set_attr`
- `packetbuf_attr`
- `packetbuf_set_addr`
- `packetbuf_addr`
- `packetbuf_holds_broadcast`
### Out-of-scope (explicitly not verified in this iteration)
- Full network stack behavior (`contiki-net` / NETSTACK / radio drivers)
- MAC/RDC scheduling and TSCH semantics
- Concurrency / interrupts / re-entrancy of the global packet buffer
- Side-channel properties (timing/power/cache)
- Cryptographic security properties (LLSEC/802.15.4 security mechanisms)
## 4) Extracted / stubbed dependencies
### Headers (local, verification-oriented versions)
- `include/packetbuf_st.h` (API + constants)
- `include/linkaddr_st.h` (minimal `linkaddr_t` model + prototypes)
Additional configuration headers (macro-only, as needed):
- LLSEC/CSMA/TSCH config headers may be stubbed to define feature macros as 0.
### C sources
- `src/packetbuf.c` (sliced or adapted version of Contiki `packetbuf.c`)
- `stubs/linkaddr_st.c` (minimal implementation of `linkaddr_copy`, `linkaddr_cmp`, and `linkaddr_null`)
### Assumptions about stubs
- `linkaddr_copy` behaves like a byte-wise copy of `linkaddr_t`
- `linkaddr_cmp` returns true iff the byte sequences are equal
- `linkaddr_null` is the all-zero address
- `memcpy/memset` follow standard C semantics (Frama-C libc models)
## 5) Build / analysis commands
### Compile slice (sanity check)
- `make` or `make parse` (depending on Makefile target names)
### Frama-C parsing
- `frama-c -cpp-extra-args="-Iinclude" src/packetbuf.c stubs/linkaddr_st.c`
### Frama-C EVA (dynamic analysis)
- `frama-c -cpp-extra-args="-Iinclude" -eva src/packetbuf.c stubs/linkaddr_st.c`
### Frama-C WP (proof)
- `frama-c -cpp-extra-args="-Iinclude" -wp src/packetbuf.c stubs/linkaddr_st.c`
## 6) Iterative slicing policy (how the slice evolves)
When a build/analyzer error occurs:
1) Identify the missing symbol/type/macro.
2) Decide whether it is:
   - a required dependency for the current objective (import minimal definition), or
   - out-of-scope (stub with a conservative definition/contract), or
   - not needed for the slice (remove/disable the corresponding code path).
3) Record the change in `DEPENDENCIES.md` (symbol, origin, rationale).
Rule:
- Do not replace `packetbuf` logic with dummy returns. Only stub external dependencies.
## 7) Next milestone
- Run EVA on the frozen slice and eliminate alarms related to obvious missing preconditions.
- Add ACSL contracts for the core functions (O1), then run WP.
- After O1 is stable, extend to Objective O2: confidentiality-relevant “no over-read / no stale disclosure” for `packetbuf_copyto`.

