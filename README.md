<p align="center">
  <img src="assets/coupe-logo.png" alt="Coupe Logo" width="128" />
</p>

<h1 align="center">Coupe</h1>

<p align="center">
  <strong>From-scratch BSD-3-Clause 2D/3D/4D vector, matrix, quaternion, and geometry library in H with drop-in <code>libgraphene-1.0</code> C ABI compatibility for <a href="https://github.com/buntatoes/pisco">Pisco</a>.</strong>
</p>

> [!NOTE]
> **Developer's Note:** I am currently in college for Computer Science and learning programming, with an understanding of the core concepts behind low-level languages and other programming languages. I personally designed this project and bounced ideas off of AI (Google Gemini / Antigravity), which assisted in its development.

## Overview

**Coupe** is the geometry and linear-algebra math library in the **[Pisco](https://github.com/buntatoes/pisco)** compatibility stack. Implemented in native **`--no-gc` H** (`src/*.hln`) with hidden ELF symbol visibility (`--visibility hidden`, linking only `libm` and `libc`), it exports the drop-in `graphene_*` C ABI surface declared in `include/graphene-1.0/graphene.h` for `gst-plugins-base` across `x86_64`, `i386`, and `aarch64` (`glibc 2.31`).

## Building & Testing

Requires **H (`hlc`)** (auto-detected via `-Dhlc-bin`, `$HLC`, `PATH`, or `$HOME/.local/bin/hlc`) and **Zig 0.17.1+**:

```bash
# H unit tests + C-ABI parity suite
zig build test --summary all

# Release build (glibc 2.31, x86-64-v2)
zig build -Doptimize=ReleaseSafe -Dglibc-compat=true
```

Outputs under `zig-out/`: `lib/libgraphene-1.0.so` (with versioned SONAME symlinks), `lib/libcoupe.a`, `include/graphene-1.0/*.h`, and `lib/pkgconfig/graphene-1.0.pc`. Direct Makefile workflow: `make HLC=/path/to/hlc test` and `make HLC=/path/to/hlc cross`.

## Releases & Changelog

See [CHANGELOG.md](CHANGELOG.md) and [GitHub Releases](https://github.com/buntatoes/coupe/releases) for version history and release notes.

## License & Non-Affiliation

Source code is `BSD-3-Clause` (`Copyright (c) 2026 buntatoes`; [LICENSE](LICENSE)). The Coupe name and logo are `All rights reserved`. Independent open-source project; not affiliated with Graphene, GStreamer, or Valve.
