<p align="center">
  <img src="assets/coupe-logo.png" alt="Coupe Logo" width="140" />
</p>

<h1 align="center">Coupe</h1>

<p align="center">
  <strong>From-scratch Apache-2.0 SIMD 2D/3D/4D vector, matrix, quaternion, and geometry library in Zig with drop-in <code>libgraphene-1.0</code> C ABI compatibility for <a href="https://github.com/buntatoes/pisco">Pisco</a>.</strong>
</p>

---

> [!NOTE]
> **Developer's Note:** I started this project simply because I enjoy building things—it was never intended for, nor expected to see, widespread adoption. I built it as a gamer as personal insurance in case Valve ever steps away from Proton or Linux gaming. Because Proton's GPL and licensing constraints are difficult to work around, this stack is meant to serve as a cleaner, faster alternative.

## Overview

**Coupe** replaces `graphene` from scratch in **Zig** using native `@Vector(4, f32)` SIMD operations and zero third-party dependencies. It produces both a native Zig/C static library (`libcoupe.a`) and a drop-in `libgraphene-1.0.so` shared library + C headers for GStreamer's OpenGL plugin pipeline inside **Pisco**.

## Building & Testing

Requires **Zig 0.17+**:

```bash
zig build test --summary all
zig build -Doptimize=ReleaseSafe -Dglibc-compat=true
```

## License

Licensed under the **Apache License 2.0** (`Apache-2.0`). See [LICENSE](LICENSE).

## Trademark & Non-Affiliation Notice

Coupe is an independent from-scratch SIMD math library and is not affiliated with or endorsed by the upstream Graphene project. C-ABI compatibility headers and symbols are provided strictly for interoperability.
