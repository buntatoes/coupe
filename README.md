<p align="center">
  <img src="assets/coupe-logo.png" alt="Coupe Logo" width="140" />
</p>

<h1 align="center">Coupe (V Language Prototype)</h1>

<p align="center">
  <strong>Drop-in V-language prototype of Coupe: from-scratch Apache-2.0 2D/3D/4D vector, matrix, and geometry library with <code>libgraphene-1.0</code> C ABI compatibility for <a href="https://github.com/buntatoes/pisco">Pisco</a>.</strong>
</p>

---

> [!NOTE]
> **Prototype Branch (`proto/v-lang`):** Swaps Coupe's Zig math modules with **V** (`-gc none` compiled through `build.zig` + `zig cc`). The primary Zig implementation remains on `main` and `unstable`.

## Overview

This prototype replaces Coupe's math implementation with pure **V** (`src/*.v`) plus a minimal 16-byte-aligned C ABI typedef header (`src/abi_types.h`), exporting the **46 `graphene_*` C ABI symbols** declared in `include/graphene-1.0/graphene.h` for `gst-plugins-base` (`libgraphene-1.0.so.0.1000.8`) and static embedding (`libcoupe.a`).

A drop-in `build.zig` wrapper translates `zig build` options (`-Dtarget`, `-Doptimize`, `-Dglibc-compat`, `--prefix`, `--prefix-lib-dir`) directly into multi-arch V-to-C transpilation (`amd64`, `x86`, `arm64`) compiled with Zig's C toolchain (`glibc 2.31` ABI) so `pisco/make/rules-zig.mk` can consume the branch without modification.

### Key Prototype Design Choices

- **`-gc none` + `posix_memalign(..., 16, ...)`:** Disables Boehm GC and signal handlers (`-d no_segfault_handler -d no_backtrace`) so `libgraphene-1.0.so` is safe for unmanaged GStreamer GL threads and preserves 16-byte alignment on `i386`, `x86_64`, and `aarch64`.
- **C ABI Alignment (`src/abi_types.h`):** Preserves `__attribute__((aligned(16)))` C struct layouts across all 3 target architectures.
- **Tradeoff vs Main Zig Branch:** Relies on `-O2` C auto-vectorization instead of Zig's explicit `@Vector(4, f32)` SIMD intrinsics.

## Building & Testing

Requires **Zig 0.17.1+** and **V 0.5+** (found via `-Dv-bin=...`, `$V`, `PATH`, `$HOME/.local/bin/v`, or `$HOME/v/v`):

```bash
# Run V unit tests and C-ABI parity executable
zig build test --summary all

# Drop-in Pisco-compatible ReleaseSafe build (glibc 2.31)
zig build -Doptimize=ReleaseSafe -Dglibc-compat=true

# Alternative direct Makefile workflow
make V=/path/to/v test
make V=/path/to/v cross
```

Installed artifacts under `zig-out/`:
- `zig-out/lib/libgraphene-1.0.so.0.1000.8` (+ `.so.0` / `.so` symlinks)
- `zig-out/lib/libcoupe.a`
- `zig-out/include/graphene-1.0/*.h`
- `zig-out/lib/pkgconfig/graphene-1.0.pc`

## Licensing & Attribution

- **Source Code (Apache-2.0):** All source code in this repository is `Copyright (c) 2026 buntatoes` and licensed under the **Apache License, Version 2.0** — see [LICENSE](LICENSE).
- **Name & Logo (All Rights Reserved):** The **Coupe** name, wordmark, and logo (`assets/coupe-logo.png`) are `Copyright (c) 2026 buntatoes. All rights reserved.`

## Trademarks & Non-Affiliation

Coupe is an independent math library by `buntatoes` and is not affiliated with, endorsed by, or sponsored by the upstream Graphene project, the GStreamer project, or Valve Corporation. C-ABI compatibility headers and `graphene_*` symbols are provided strictly for technical interoperability.
