// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes

const std = @import("std");
const builtin = @import("builtin");

fn applyPortableX86Baseline(query: std.Target.Query) std.Target.Query {
    var out = query;
    const arch = out.cpu_arch orelse builtin.cpu.arch;
    if (arch == .x86_64 and out.cpu_model == .determined_by_arch_os) {
        out.cpu_model = .{ .explicit = &std.Target.x86.cpu.x86_64_v2 };
    }
    return out;
}

fn resolveVCompiler(b: *std.Build, override: ?[]const u8) []const u8 {
    if (override) |v_path| return v_path;
    if (b.graph.environ_map.get("V")) |v_env| {
        if (v_env.len > 0) return v_env;
    }

    if (b.graph.environ_map.get("HOME")) |home| {
        const candidates = [_][]const u8{
            "v",
            b.fmt("{s}/.local/bin/v", .{home}),
            b.fmt("{s}/v/v", .{home}),
        };
        if (b.findProgram(.{ .names = &candidates })) |found| return found;
    } else {
        if (b.findProgram(.{ .names = &.{"v"} })) |found| return found;
    }
    return "v";
}

pub fn build(b: *std.Build) void {
    const target_query = applyPortableX86Baseline(b.standardTargetOptionsQueryOnly(.{}));
    const target = b.resolveTargetQuery(target_query);
    const optimize = b.standardOptimizeOption(.{});
    const glibc_compat = b.option(bool, "glibc-compat", "Target glibc 2.31 for broad Linux compatibility (default: true in Release builds)") orelse (optimize != .debug);
    const v_bin_opt = b.option([]const u8, "v-bin", "Path to V compiler binary (defaults to $V, PATH, $HOME/.local/bin/v, or $HOME/v/v)");

    const eff_target = if (glibc_compat and target.result.os.tag == .linux and target.result.abi.isGnu()) blk: {
        var compat_query = target_query;
        compat_query.cpu_arch = target.result.cpu.arch;
        compat_query.os_tag = .linux;
        compat_query.abi = .gnu;
        compat_query.glibc_version = .{ .major = 2, .minor = 31, .patch = 0 };
        break :blk b.resolveTargetQuery(compat_query);
    } else target;

    const v_bin = resolveVCompiler(b, v_bin_opt);
    const v_arch: []const u8 = switch (eff_target.result.cpu.arch) {
        .x86 => "x86",
        .aarch64 => "arm64",
        else => "amd64",
    };

    // Transpile V modules to standalone C for the requested target architecture.
    const v_emit = b.addSystemCommand(&.{
        v_bin,
        "-arch",
        v_arch,
        "-nocache",
        "-shared",
        "-gc",
        "none",
        "-d",
        "no_segfault_handler",
        "-d",
        "no_backtrace",
        "-prod",
        "-o",
    });
    const generated_c = v_emit.addOutputFileArg("coupe.c");
    v_emit.addArg("src");
    v_emit.setCwd(b.path("."));
    v_emit.addFileInput(b.path("v.mod"));
    v_emit.addFileInput(b.path("src/abi_types.h"));
    v_emit.addFileInput(b.path("src/vec.v"));
    v_emit.addFileInput(b.path("src/matrix.v"));
    v_emit.addFileInput(b.path("src/geom.v"));
    v_emit.addFileInput(b.path("src/c_abi.v"));

    const coupe_mod = b.createModule(.{
        .target = eff_target,
        .optimize = optimize,
        .link_libc = true,
        .strip = (optimize != .debug),
    });
    coupe_mod.addIncludePath(b.path("src"));
    coupe_mod.addCSourceFile(.{
        .file = generated_c,
        .flags = &.{ "-fPIC", "-fvisibility=hidden" },
    });
    coupe_mod.linkSystemLibrary("m", .{});

    // Drop-in libgraphene-1.0 shared library for GStreamer GL and native C consumers.
    const graphene_so = b.addLibrary(.{
        .name = "graphene-1.0",
        .root_module = coupe_mod,
        .linkage = .dynamic,
        .version = .{ .major = 0, .minor = 1000, .patch = 8 },
    });
    b.installArtifact(graphene_so);

    // Static library for direct C embedding.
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

    // Unit + C-ABI parity test suite.
    const test_step = b.step("test", "Run Coupe V unit tests and C-ABI parity tests");
    const v_unit = b.addSystemCommand(&.{ v_bin, "-gc", "none", "test", "src/coupe_test.v" });
    v_unit.setCwd(b.path("."));
    test_step.dependOn(&v_unit.step);

    const parity_mod = b.createModule(.{
        .target = eff_target,
        .optimize = optimize,
        .link_libc = true,
    });
    parity_mod.addIncludePath(b.path("include"));
    parity_mod.addCSourceFile(.{ .file = b.path("tests/c_abi_parity.c"), .flags = &.{} });
    parity_mod.linkLibrary(graphene_so);
    parity_mod.linkSystemLibrary("m", .{});

    const parity_exe = b.addExecutable(.{
        .name = "coupe-c-abi-parity",
        .root_module = parity_mod,
    });
    const run_parity = b.addRunArtifact(parity_exe);
    test_step.dependOn(&run_parity.step);
}
