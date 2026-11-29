// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const glibc_compat = b.option(bool, "glibc-compat", "Target glibc 2.31 for broad Linux compatibility") orelse false;

    const eff_target = if (glibc_compat and target.result.os.tag == .linux)
        b.resolveTargetQuery(.{
            .cpu_arch = target.result.cpu.arch,
            .os_tag = .linux,
            .abi = .gnu,
            .glibc_version = .{ .major = 2, .minor = 31, .patch = 0 },
        })
    else
        target;

    const coupe_mod = b.createModule(.{
        .root_source_file = b.path("src/root.zig"),
        .target = eff_target,
        .optimize = optimize,
        .link_libc = true,
        .strip = (optimize != .debug),
    });

    // Drop-in libgraphene-1.0 shared library for GStreamer GL and native C consumers.
    const graphene_so = b.addLibrary(.{
        .name = "graphene-1.0",
        .root_module = coupe_mod,
        .linkage = .dynamic,
        .version = .{ .major = 0, .minor = 1000, .patch = 8 },
    });
    b.installArtifact(graphene_so);

    // Static library for direct Zig/C embedding.
    const coupe_static = b.addLibrary(.{
        .name = "coupe",
        .root_module = coupe_mod,
        .linkage = .static,
    });
    b.installArtifact(coupe_static);

    // Install C headers and relocatable pkg-config descriptor.
    b.installDirectory(.{
        .source_dir = b.path("include"),
        .install_dir = .header,
        .install_subdir = "",
    });
    b.installDirectory(.{
        .source_dir = b.path("pkgconfig"),
        .install_dir = .lib,
        .install_subdir = "pkgconfig",
    });

    const test_step = b.step("test", "Run Coupe SIMD math and C-ABI unit tests");
    const unit_tests = b.addTest(.{ .root_module = coupe_mod });
    test_step.dependOn(&b.addRunArtifact(unit_tests).step);
}
