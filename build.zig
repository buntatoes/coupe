// SPDX-License-Identifier: BSD-3-Clause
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

fn resolveHCompiler(b: *std.Build, override: ?[]const u8) []const u8 {
    if (override) |hlc_path| return hlc_path;
    if (b.graph.environ_map.get("HLC")) |hlc_env| {
        if (hlc_env.len > 0) return hlc_env;
    }

    if (b.graph.environ_map.get("HOME")) |home| {
        const candidates = [_][]const u8{
            "hlc",
            b.fmt("{s}/.local/bin/hlc", .{home}),
        };
        if (b.findProgram(.{ .names = &candidates })) |found| return found;
    } else {
        if (b.findProgram(.{ .names = &.{"hlc"} })) |found| return found;
    }
    return "hlc";
}

pub fn build(b: *std.Build) void {
    const target_query = applyPortableX86Baseline(b.standardTargetOptionsQueryOnly(.{}));
    const target = b.resolveTargetQuery(target_query);
    const optimize = b.standardOptimizeOption(.{});
    const glibc_compat = b.option(bool, "glibc-compat", "Target glibc 2.31 for broad Linux compatibility (default: true in Release builds)") orelse (optimize != .debug);
    const hlc_bin_opt = b.option([]const u8, "hlc-bin", "Path to H compiler binary (defaults to $HLC, PATH, or $HOME/.local/bin/hlc)");

    const eff_target = if (glibc_compat and target.result.os.tag == .linux and target.result.abi.isGnu()) blk: {
        var compat_query = target_query;
        compat_query.cpu_arch = target.result.cpu.arch;
        compat_query.os_tag = .linux;
        compat_query.abi = .gnu;
        compat_query.glibc_version = .{ .major = 2, .minor = 31, .patch = 0 };
        break :blk b.resolveTargetQuery(compat_query);
    } else target;

    const hlc_bin = resolveHCompiler(b, hlc_bin_opt);
    const hlc_target: []const u8 = switch (eff_target.result.cpu.arch) {
        .x86 => "i686-linux-gnu",
        .aarch64 => "aarch64-linux-gnu",
        else => "x86_64-linux-gnu",
    };
    const hlc_opt: []const u8 = switch (optimize) {
        .debug => "-O0",
        .safe, .small => "-O2",
        .fast => "-O3",
    };

    const hlc_obj = b.addSystemCommand(&.{
        hlc_bin,
        "-c",
        "--no-gc",
        "--pic",
        "--visibility",
        "hidden",
        "--target",
        hlc_target,
    });
    if (eff_target.result.cpu.arch == .x86_64) {
        hlc_obj.addArgs(&.{ "--cpu", "x86-64-v2" });
    }
    hlc_obj.addArgs(&.{ hlc_opt, "-I", "src", "src/c_abi.hln", "-o" });
    const coupe_obj = hlc_obj.addOutputFileArg("coupe.o");
    hlc_obj.setCwd(b.path("."));
    hlc_obj.addFileInput(b.path("h.toml"));
    hlc_obj.addFileInput(b.path("src/vec.hln"));
    hlc_obj.addFileInput(b.path("src/matrix.hln"));
    hlc_obj.addFileInput(b.path("src/geom.hln"));
    hlc_obj.addFileInput(b.path("src/c_abi.hln"));

    const coupe_mod = b.createModule(.{
        .target = eff_target,
        .optimize = optimize,
        .link_libc = true,
        .strip = (optimize != .debug),
    });
    coupe_mod.addObjectFile(coupe_obj);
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
    const test_step = b.step("test", "Run Coupe H unit tests and C-ABI parity tests");
    const hlc_unit = b.addSystemCommand(&.{ hlc_bin, "test" });
    hlc_unit.setCwd(b.path("."));
    test_step.dependOn(&hlc_unit.step);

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
