# Changelog

All notable changes to Coupe will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- From-scratch 2D/3D/4D vector, matrix, quaternion, and geometry library with drop-in `libgraphene-1.0` C ABI compatibility (`include/graphene-1.0/graphene.h`) for GStreamer GL (`gst-plugins-base`).
- `pkg-config` metadata (`graphene-1.0.pc`), multi-arch build targets (`x86_64`, `i386`, `aarch64`), and H unit + C-ABI parity test suite.

### Changed
- Rewrote Coupe completely from V to native `--no-gc` H (`src/*.hln`, `--cpu x86-64-v2 --visibility hidden`), removing the V toolchain dependency while preserving exact `libgraphene-1.0` C ABI symbol parity and linking only `libm` and `libc`.
- Defaulted `x86_64` release builds to the portable `x86_64_v2` baseline (`glibc 2.31`).
- Standardized repository layout, Linux `x86_64` platform documentation, licensing, trademark notices, and static `README.md`.
- Relicensed Coupe from `Apache-2.0` to `BSD-3-Clause` across `LICENSE`, `NOTICE`, documentation, and source SPDX headers.

### Fixed
- C ABI interop and build fixes across toolchain transitions.
