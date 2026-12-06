// SPDX-License-Identifier: BSL-1.0

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // fluxion-dyn: opening a shared library and filling a struct of function
    // pointers from a resolver, which is the general form of what `library`
    // and `loader` do.
    const dyn = b.dependency("fluxion_dyn", .{
        .target = target,
        .optimize = optimize,
    });

    // The importable module. Consumers do:
    //   const opengl = @import("fluxion_gl");
    const mod = b.addModule("fluxion_gl", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "fluxion_dyn", .module = dyn.module("fluxion_dyn") },
        },
    });

    // zig build test
    const tests = b.addTest(.{
        .name = "fluxion-gl-tests",
        .root_module = mod,
    });
    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run the library test suite");
    test_step.dependOn(&run_tests.step);

    // zig build bench [-- --out gl.json]: the table loaded, draws, state
    // changes and uploads on a real driver, through a hidden window's context
    // (Windows). Always optimised, the library and fluxion-dyn with it: a
    // debug build's timings say nothing.
    const bench_optimize: std.lang.Optimize = if (optimize == .debug) .fast else optimize;
    const bench_dyn = b.dependency("fluxion_dyn", .{ .target = target, .optimize = bench_optimize }).module("fluxion_dyn");
    const bench_lib = b.createModule(.{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = bench_optimize,
        .imports = &.{.{ .name = "fluxion_dyn", .module = bench_dyn }},
    });
    const bench_mod = b.createModule(.{
        .root_source_file = b.path("bench/bench.zig"),
        .target = target,
        .optimize = bench_optimize,
        .imports = &.{.{ .name = "fluxion_gl", .module = bench_lib }},
    });
    const bench = b.addExecutable(.{ .name = "fluxion-gl-bench", .root_module = bench_mod });
    const run_bench = b.addRunArtifact(bench);
    run_bench.addPassthruArgs();
    b.step("bench", "Time loading, draw calls, state changes and uploads on this machine's OpenGL").dependOn(&run_bench.step);

    // zig build docs -> zig-out/docs
    const docs_lib = b.addLibrary(.{
        .name = "fluxion-gl",
        .root_module = mod,
    });
    const install_docs = b.addInstallDirectory(.{
        .source_dir = docs_lib.getEmittedDocs(),
        .install_dir = .prefix,
        .install_subdir = "docs",
    });
    const docs_step = b.step("docs", "Generate API documentation into zig-out/docs");
    docs_step.dependOn(&install_docs.step);
}
