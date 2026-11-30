<p align="center">
  <img src="assets/coupe-logo.png" alt="Coupe Logo" width="140" />
</p>

<h1 align="center">Coupe</h1>

<p align="center">
  <strong>From-scratch Apache-2.0 SIMD 2D/3D/4D vector, matrix, quaternion, and geometry library in Zig with drop-in <code>libgraphene-1.0</code> C ABI compatibility for <a href="https://github.com/buntatoes/pisco">Pisco</a>.</strong>
</p>

---

## Overview

**Coupe** replaces `graphene` from scratch in 100% pure **Zig** (zero C implementation code) using native `@Vector(4, f32)` SIMD operations and zero third-party dependencies. It produces both a native Zig/C static library (`libcoupe.a`) and a drop-in `libgraphene-1.0.so` shared library — exporting thin C ABI compatibility headers in `include/graphene-1.0/` for drop-in C and GStreamer linking — with **100% `gst-plugins-base` `libgraphene-1.0` C-ABI parity** (vectors, points, sizes, rectangles, matrices, quaternions, Euler angles, planes, boxes, triangles, frustums, spheres, rays, and quads) for GStreamer's OpenGL plugin pipeline inside **Pisco**.

## Building & Testing

Requires **Zig 0.17+**:

```bash
zig build test --summary all
zig build -Doptimize=ReleaseSafe -Dglibc-compat=true
```

## Licensing & Attribution

- **Source Code (Apache-2.0)**: All source code in this repository is `Copyright (c) 2026 buntatoes` and licensed under the **Apache License, Version 2.0** — see [LICENSE](LICENSE).
- **Name & Logo (All Rights Reserved)**: The **Coupe** name, wordmark, and logo (`assets/coupe-logo.png`) are `Copyright (c) 2026 buntatoes. All rights reserved.` The Apache License 2.0 does not grant trademark rights to use the Coupe name or logo except as required for reasonable and customary attribution.

## Trademarks & Non-Affiliation

Coupe is an independent from-scratch SIMD math library by `buntatoes` and is not affiliated with, endorsed by, or sponsored by the upstream Graphene project, the GStreamer project, or Valve Corporation. Steam and Proton are trademarks or registered trademarks of Valve Corporation. C-ABI compatibility headers and `graphene_*` symbols are provided strictly for technical interoperability.
