<p align="center">
  <img src="assets/coupe-logo.png" alt="Coupe Logo" width="128" />
</p>

<h1 align="center">Coupe</h1>

<p align="center">
  <strong>From-scratch Apache-2.0 2D/3D/4D vector, matrix, quaternion, and geometry library in V with drop-in <code>libgraphene-1.0</code> C ABI compatibility for <a href="https://github.com/buntatoes/pisco">Pisco</a>.</strong>
</p>

> [!NOTE]
> **Developer's Note:** I am currently in college for Computer Science and learning programming, with an understanding of the core concepts behind low-level languages and other programming languages. I personally designed this project and bounced ideas off of AI (Google Gemini / Antigravity), which assisted in its development.

## Overview

Implemented in **`-gc none` V** (`src/*.v`) with a 16-byte-aligned C ABI header (`src/abi_types.h`) and `-fvisibility=hidden` symbol isolation, exporting all **49 `graphene_*` C ABI symbols** declared in `include/graphene-1.0/graphene.h` for `gst-plugins-base` across `x86_64`, `i386`, and `aarch64` (`glibc 2.31`).

## Building & Testing

Requires **Zig 0.17.1+** and **V 0.5+** (auto-detected via `-Dv-bin`, `$V`, `PATH`, `$HOME/.local/bin/v`, or `$HOME/v/v`):

```bash
# V unit tests + C-ABI parity suite
zig build test --summary all

# Release build (glibc 2.31, x86_64_v2)
zig build -Doptimize=ReleaseSafe -Dglibc-compat=true
```

Outputs under `zig-out/`: `lib/libgraphene-1.0.so.0.1000.8` (+ `.so.0`/`.so`), `lib/libcoupe.a`, `include/graphene-1.0/*.h`, and `lib/pkgconfig/graphene-1.0.pc`. Direct Makefile workflow: `make V=/path/to/v test` and `make V=/path/to/v cross`.

## License & Non-Affiliation

Source code is `Apache-2.0` (`Copyright (c) 2026 buntatoes`; [LICENSE](LICENSE)). The Coupe name and logo are `All rights reserved`. Independent open-source project; not affiliated with Graphene, GStreamer, or Valve.
