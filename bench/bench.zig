// SPDX-License-Identifier: CC0-1.0

//! The OpenGL command table and a real driver behind it, timed: filling the
//! table, draw calls, changing state between them, and uploading buffers and
//! textures.
//!
//!   zig build bench                       timings, printed
//!   zig build bench -- --out gl.json      and written as fluxion-bench-v1
//!   zig build bench -- --only draw --quick
//!
//! The library makes no contexts, so this program makes its own: a hidden
//! window and an OpenGL 3.3 core context through WGL, on Windows only.
//! Everything is drawn into a 256x256 RGBA8 framebuffer object, never shown.
//!
//! Two kinds of time are reported. Cases ending in `-submit` time the CPU
//! side alone - the calls, then `glFlush` so the commands reach the driver -
//! and say nothing of when the GPU is done. Cases ending in `-finish` also
//! wait in `glFinish`, so they are the wall time until the GPU has finished;
//! those carry `gpu_ns_mean` as well, the GPU's own time for the same work
//! from a `GL_TIME_ELAPSED` query around it, averaged over every operation.
//! Data comes from a fixed seed, so every run uploads the same bytes.

const std = @import("std");
const builtin = @import("builtin");
const opengl = @import("fluxion_gl");

const Allocator = std.mem.Allocator;
const Io = std.Io;
const c = opengl.enums;
const Gl = opengl.Gl;

const lib_name = "gl";

const target_size = 256;
const upload_buffer_bytes = 16 << 20;
const upload_texture_side = 2048;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    var options: Options = .{};
    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        const a = args[i];
        const value = if (i + 1 < args.len) args[i + 1] else "";
        if (std.mem.eql(u8, a, "--out")) {
            options.out_path = value;
            i += 1;
        } else if (std.mem.eql(u8, a, "--only")) {
            options.only = value;
            i += 1;
        } else if (std.mem.eql(u8, a, "--rounds")) {
            options.rounds = std.math.clamp(try std.fmt.parseInt(usize, value, 10), 1, max_rounds);
            i += 1;
        } else if (std.mem.eql(u8, a, "--quick")) {
            options.rounds = 5;
        } else {
            std.debug.print("unknown argument: {s}\n", .{a});
            return error.BadArgument;
        }
    }

    var stdout_buffer: [4096]u8 = undefined;
    var stdout: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const out = &stdout.interface;
    defer out.flush() catch {};

    if (builtin.os.tag != .windows) {
        try out.print("this bench makes its OpenGL context through WGL, so it runs on Windows only\n", .{});
        return error.Unsupported;
    }

    var context = try Context.open();
    defer context.close();

    var opengl32 = try opengl.openGl();
    defer opengl32.close();
    const chain: opengl.Chain = .{ .context = Context.getProcAddress, .library = &opengl32 };

    var api: Gl = undefined;
    try api.load(chain);
    const renderer = api.string(c.renderer) orelse "unknown";
    const gl_version = api.string(c.version) orelse "unknown";

    var bench: Bench = .{ .io = io, .arena = arena, .out = out, .options = options, .gpu = renderer, .api_version = gl_version };
    try out.print("{s}\nOpenGL {s}\n", .{ renderer, gl_version });
    try bench.header();

    // ------------------------------------------------------------- loading
    {
        var case: LoadTable = .{ .chain = chain };
        try bench.run("load-table-gl33", &case, .{ .units = comptime opengl.loader.names(Gl).len, .unit_name = "commands_s" });
    }
    {
        var case: ExtensionNames = .{ .api = &api };
        try case.run();
        try bench.run("extension-names", &case, .{ .units = case.found, .unit_name = "names_s" });
    }

    // ------------------------------------------------------------- drawing
    var scene = try Scene.init(&api, arena);
    defer scene.deinit();
    try scene.check();

    {
        var case: Draws = .{ .scene = &scene, .count = 10_000, .mode = .same_state, .wait = false };
        try bench.run("draw-arrays-10k-submit", &case, .{ .units = 10_000, .unit_name = "draws_s" });
    }
    {
        var case: Draws = .{ .scene = &scene, .count = 10_000, .mode = .same_state, .wait = true };
        try bench.run("draw-arrays-10k-finish", &case, .{ .units = 10_000, .unit_name = "draws_s" });
        bench.figure("gpu_ns_mean", case.gpuMean());
    }
    {
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .same_state, .wait = false };
        try bench.run("draw-1k-same-state-submit", &case, .{ .units = 1_000, .unit_name = "draws_s" });
    }
    const same_state_ns = bench.lastMedian();
    {
        // Each draw under the other program, vertex array and texture than
        // the one before: three binds a draw, every one a real change.
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .switch_program_vao_texture, .wait = false };
        try bench.run("draw-1k-switch-program-vao-texture-submit", &case, .{ .units = 1_000, .unit_name = "draws_s" });
        bench.figure("state_change_ns", perDrawDifference(bench.lastMedian(), same_state_ns, 1_000));
    }
    {
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .switch_texture, .wait = false };
        try bench.run("draw-1k-switch-texture-submit", &case, .{ .units = 1_000, .unit_name = "draws_s" });
        bench.figure("state_change_ns", perDrawDifference(bench.lastMedian(), same_state_ns, 1_000));
    }
    {
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .uniform_each_draw, .wait = false };
        try bench.run("draw-1k-uniform-each-draw-submit", &case, .{ .units = 1_000, .unit_name = "draws_s" });
        bench.figure("state_change_ns", perDrawDifference(bench.lastMedian(), same_state_ns, 1_000));
    }
    // The same pair waited on: a driver that only queues on the calling
    // thread shows its validation cost here rather than in `-submit`.
    {
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .same_state, .wait = true };
        try bench.run("draw-1k-same-state-finish", &case, .{ .units = 1_000, .unit_name = "draws_s" });
        bench.figure("gpu_ns_mean", case.gpuMean());
    }
    const same_state_finish_ns = bench.lastMedian();
    {
        var case: Draws = .{ .scene = &scene, .count = 1_000, .mode = .switch_program_vao_texture, .wait = true };
        try bench.run("draw-1k-switch-program-vao-texture-finish", &case, .{ .units = 1_000, .unit_name = "draws_s" });
        bench.figure("gpu_ns_mean", case.gpuMean());
        bench.figure("state_change_ns", perDrawDifference(bench.lastMedian(), same_state_finish_ns, 1_000));
    }

    // ------------------------------------------------------------- uploads
    {
        var case: BufferUpload = .{ .scene = &scene, .mapped = false };
        try bench.run("buffer-subdata-16mib-finish", &case, .{});
        bench.figure("gpu_ns_mean", case.gpuMean());
    }
    {
        var case: BufferUpload = .{ .scene = &scene, .mapped = true };
        try bench.run("buffer-map-write-16mib-finish", &case, .{});
        bench.figure("gpu_ns_mean", case.gpuMean());
    }
    {
        var case: TextureUpload = .{ .scene = &scene };
        try bench.run("texture-subimage-rgba8-2048-finish", &case, .{ .units = upload_texture_side * upload_texture_side, .unit_name = "texels_s" });
        bench.figure("gpu_ns_mean", case.gpuMean());
    }

    try scene.check();
    try bench.finish(gpa);
}

// -------------------------------------------------------------------------
// The cases
// -------------------------------------------------------------------------

/// The whole 3.3 table, every command asked of `wglGetProcAddress` and then,
/// for the 1.1 ones it will not give, of `opengl32.dll`'s exports.
const LoadTable = struct {
    chain: opengl.Chain,
    table: Gl = undefined,
    bytes: u64 = 0,

    pub fn run(self: *LoadTable) !void {
        try self.table.load(self.chain);
        std.mem.doNotOptimizeAway(&self.table);
    }
};

const ExtensionNames = struct {
    api: *const Gl,
    names: [1024][]const u8 = undefined,
    found: u64 = 0,
    bytes: u64 = 0,

    pub fn run(self: *ExtensionNames) !void {
        const set = self.api.extensionNames(&self.names);
        self.found = set.count();
        std.mem.doNotOptimizeAway(set.names.ptr);
        if (set.count() == 0) return error.NoExtensions;
    }
};

/// A GL_TIME_ELAPSED query around each operation, summed.
const GpuTimer = struct {
    total_ns: u64 = 0,
    operations: u64 = 0,

    fn mean(self: GpuTimer) f64 {
        if (self.operations == 0) return 0;
        return @as(f64, @floatFromInt(self.total_ns)) / @as(f64, @floatFromInt(self.operations));
    }

    fn begin(_: *GpuTimer, scene: *Scene) void {
        scene.api.beginQuery(c.time_elapsed, scene.query);
    }

    /// After `glFinish` the result is there to be read without a stall.
    fn end(self: *GpuTimer, scene: *Scene) void {
        const api = scene.api;
        api.endQuery(c.time_elapsed);
        api.finish();
        var ns: [1]opengl.types.Uint = .{0};
        api.getQueryObjectuiv(scene.query, c.query_result, &ns);
        self.total_ns += ns[0];
        self.operations += 1;
    }
};

const Draws = struct {
    scene: *Scene,
    count: u32,
    mode: Mode,
    /// Wait for the GPU and time it, or only submit.
    wait: bool,
    timer: GpuTimer = .{},
    bytes: u64 = 0,

    const Mode = enum { same_state, switch_program_vao_texture, switch_texture, uniform_each_draw };

    pub fn run(self: *Draws) !void {
        const s = self.scene;
        const api = s.api;
        if (self.wait) self.timer.begin(s);
        api.useProgram(s.programs[0]);
        api.bindVertexArray(s.vaos[0]);
        api.bindTexture(c.texture_2d, s.textures[0]);
        for (0..self.count) |k| {
            const which = k & 1;
            switch (self.mode) {
                .same_state => {},
                .switch_program_vao_texture => {
                    api.useProgram(s.programs[which]);
                    api.bindVertexArray(s.vaos[which]);
                    api.bindTexture(c.texture_2d, s.textures[which]);
                },
                .switch_texture => api.bindTexture(c.texture_2d, s.textures[which]),
                .uniform_each_draw => {
                    const x: f32 = @as(f32, @floatFromInt(k % 64)) / 64.0 - 0.5;
                    api.uniform4f(s.offset_locations[0], x, -0.5, 0.02, 0.02);
                },
            }
            api.drawArrays(c.triangles, 0, 3);
        }
        if (self.wait) self.timer.end(s) else api.flush();
    }

    fn gpuMean(self: Draws) f64 {
        return self.timer.mean();
    }
};

const BufferUpload = struct {
    scene: *Scene,
    mapped: bool,
    timer: GpuTimer = .{},
    bytes: u64 = upload_buffer_bytes,

    pub fn run(self: *BufferUpload) !void {
        const s = self.scene;
        const api = s.api;
        self.timer.begin(s);
        api.bindBuffer(c.array_buffer, s.upload_buffer);
        if (self.mapped) {
            const where = api.mapBufferRange(c.array_buffer, 0, upload_buffer_bytes, c.map_write_bit | c.map_invalidate_buffer_bit) orelse return error.MapFailed;
            const bytes: [*]u8 = @ptrCast(where);
            @memcpy(bytes[0..upload_buffer_bytes], s.upload_data);
            if (api.unmapBuffer(c.array_buffer) == 0) return error.MapLost;
        } else {
            api.bufferSubData(c.array_buffer, 0, upload_buffer_bytes, s.upload_data.ptr);
        }
        // Something has to read the buffer, or the copy may wait for a use.
        api.bindVertexArray(s.vaos[0]);
        api.useProgram(s.programs[0]);
        api.drawArrays(c.triangles, 0, 3);
        self.timer.end(s);
    }

    fn gpuMean(self: BufferUpload) f64 {
        return self.timer.mean();
    }
};

const TextureUpload = struct {
    scene: *Scene,
    timer: GpuTimer = .{},
    bytes: u64 = upload_texture_side * upload_texture_side * 4,

    pub fn run(self: *TextureUpload) !void {
        const s = self.scene;
        const api = s.api;
        self.timer.begin(s);
        api.bindTexture(c.texture_2d, s.upload_texture);
        api.texSubImage2D(c.texture_2d, 0, 0, 0, upload_texture_side, upload_texture_side, c.rgba, c.unsigned_byte, s.upload_data.ptr);
        self.timer.end(s);
    }

    fn gpuMean(self: TextureUpload) f64 {
        return self.timer.mean();
    }
};

fn perDrawDifference(changed_ns: u64, same_ns: u64, draws: u64) f64 {
    const diff = @as(f64, @floatFromInt(changed_ns)) - @as(f64, @floatFromInt(same_ns));
    return diff / @as(f64, @floatFromInt(draws));
}

// -------------------------------------------------------------------------
// What is drawn with
// -------------------------------------------------------------------------

const vertex_source =
    \\#version 330 core
    \\uniform vec4 offset_scale;
    \\void main() {
    \\    vec2 corner = vec2(float(gl_VertexID & 1), float(gl_VertexID >> 1));
    \\    gl_Position = vec4(corner * offset_scale.zw + offset_scale.xy, 0.0, 1.0);
    \\}
;

const fragment_sources = [2][:0]const u8{
    \\#version 330 core
    \\uniform sampler2D picture;
    \\out vec4 color;
    \\void main() { color = texture(picture, vec2(0.5)); }
    ,
    \\#version 330 core
    \\uniform sampler2D picture;
    \\out vec4 color;
    \\void main() { color = texture(picture, vec2(0.25)).bgra * 0.5; }
};

/// Two programs, two empty vertex arrays (the vertices come from
/// `gl_VertexID`), two small textures, the target and the upload objects.
const Scene = struct {
    api: *const Gl,
    programs: [2]opengl.types.Uint = .{ 0, 0 },
    offset_locations: [2]opengl.types.Int = .{ -1, -1 },
    vaos: [2]opengl.types.Uint = .{ 0, 0 },
    textures: [2]opengl.types.Uint = .{ 0, 0 },
    target_texture: opengl.types.Uint = 0,
    framebuffer: opengl.types.Uint = 0,
    upload_buffer: opengl.types.Uint = 0,
    upload_texture: opengl.types.Uint = 0,
    query: opengl.types.Uint = 0,
    upload_data: []u8,

    fn init(api: *const Gl, arena: Allocator) !Scene {
        const data = try arena.alloc(u8, upload_buffer_bytes);
        var prng = std.Random.DefaultPrng.init(0x61_b3_9c);
        prng.random().bytes(data);
        var s: Scene = .{ .api = api, .upload_data = data };

        for (&s.programs, &s.offset_locations, fragment_sources, 0..) |*program, *location, fragment, k| {
            program.* = try link(api, vertex_source, fragment);
            api.useProgram(program.*);
            location.* = api.getUniformLocation(program.*, "offset_scale");
            api.uniform4f(location.*, -0.5 + 0.1 * @as(f32, @floatFromInt(k)), -0.5, 0.02, 0.02);
            api.uniform1i(api.getUniformLocation(program.*, "picture"), 0);
        }
        api.genVertexArrays(2, &s.vaos);
        api.genTextures(2, &s.textures);
        for (s.textures, 0..) |texture, k| {
            var texels: [16 * 16 * 4]u8 = undefined;
            @memset(&texels, @intCast(40 + 80 * k));
            api.bindTexture(c.texture_2d, texture);
            api.texImage2D(c.texture_2d, 0, @intCast(c.rgba8), 16, 16, 0, c.rgba, c.unsigned_byte, &texels);
            api.texParameteri(c.texture_2d, c.texture_min_filter, @intCast(c.nearest));
            api.texParameteri(c.texture_2d, c.texture_mag_filter, @intCast(c.nearest));
        }
        api.activeTexture(c.texture0);

        var one: [1]opengl.types.Uint = undefined;
        api.genTextures(1, &one);
        s.target_texture = one[0];
        api.bindTexture(c.texture_2d, s.target_texture);
        api.texImage2D(c.texture_2d, 0, @intCast(c.rgba8), target_size, target_size, 0, c.rgba, c.unsigned_byte, null);
        api.texParameteri(c.texture_2d, c.texture_min_filter, @intCast(c.nearest));
        api.genFramebuffers(1, &one);
        s.framebuffer = one[0];
        api.bindFramebuffer(c.framebuffer, s.framebuffer);
        api.framebufferTexture2D(c.framebuffer, c.color_attachment0, c.texture_2d, s.target_texture, 0);
        if (api.checkFramebufferStatus(c.framebuffer) != c.framebuffer_complete) return error.FramebufferIncomplete;
        api.viewport(0, 0, target_size, target_size);
        api.clearColor(0.1, 0.1, 0.12, 1);
        api.clear(c.color_buffer_bit);

        api.genBuffers(1, &one);
        s.upload_buffer = one[0];
        api.bindBuffer(c.array_buffer, s.upload_buffer);
        api.bufferData(c.array_buffer, upload_buffer_bytes, null, c.stream_draw);

        api.genTextures(1, &one);
        s.upload_texture = one[0];
        api.bindTexture(c.texture_2d, s.upload_texture);
        api.texImage2D(c.texture_2d, 0, @intCast(c.rgba8), upload_texture_side, upload_texture_side, 0, c.rgba, c.unsigned_byte, null);
        api.texParameteri(c.texture_2d, c.texture_min_filter, @intCast(c.nearest));
        api.pixelStorei(c.unpack_alignment, 4);

        api.genQueries(1, &one);
        s.query = one[0];
        api.finish();
        return s;
    }

    fn deinit(s: *Scene) void {
        const api = s.api;
        api.deleteQueries(1, &.{s.query});
        api.deleteTextures(1, &.{s.upload_texture});
        api.deleteBuffers(1, &.{s.upload_buffer});
        api.deleteFramebuffers(1, &.{s.framebuffer});
        api.deleteTextures(1, &.{s.target_texture});
        api.deleteTextures(2, &s.textures);
        api.deleteVertexArrays(2, &s.vaos);
        for (s.programs) |program| api.deleteProgram(program);
    }

    /// Any error the driver recorded is a bench that measured the wrong thing.
    fn check(s: *Scene) !void {
        if (s.api.checkError()) |code| {
            std.debug.print("GL error 0x{x}\n", .{code});
            return error.GlError;
        }
    }
};

fn compile(api: *const Gl, kind: opengl.types.Enum, source: [:0]const u8) !opengl.types.Uint {
    const shader = api.createShader(kind);
    const sources = [_][*:0]const u8{source.ptr};
    api.shaderSource(shader, 1, &sources, null);
    api.compileShader(shader);
    var ok: [1]opengl.types.Int = .{0};
    api.getShaderiv(shader, c.compile_status, &ok);
    if (ok[0] == 0) {
        var log: [1024]u8 = undefined;
        var len: opengl.types.Sizei = 0;
        api.getShaderInfoLog(shader, log.len, &len, &log);
        std.debug.print("shader: {s}\n", .{log[0..@intCast(len)]});
        return error.ShaderCompile;
    }
    return shader;
}

fn link(api: *const Gl, vertex: [:0]const u8, fragment: [:0]const u8) !opengl.types.Uint {
    const vs = try compile(api, c.vertex_shader, vertex);
    defer api.deleteShader(vs);
    const fs = try compile(api, c.fragment_shader, fragment);
    defer api.deleteShader(fs);
    const program = api.createProgram();
    api.attachShader(program, vs);
    api.attachShader(program, fs);
    api.linkProgram(program);
    var ok: [1]opengl.types.Int = .{0};
    api.getProgramiv(program, c.link_status, &ok);
    if (ok[0] == 0) return error.ProgramLink;
    return program;
}

// -------------------------------------------------------------------------
// A hidden window and a 3.3 core context, through WGL
// -------------------------------------------------------------------------

const Context = struct {
    window: *anyopaque,
    dc: *anyopaque,
    rc: *anyopaque,

    const W = struct {
        const HWND = *anyopaque;
        const HDC = *anyopaque;
        const HGLRC = *anyopaque;
        const WndProc = *const fn (?HWND, u32, usize, isize) callconv(.winapi) isize;

        const WindowClass = extern struct {
            size: u32 = @sizeOf(WindowClass),
            style: u32 = 0,
            procedure: WndProc,
            class_extra: i32 = 0,
            window_extra: i32 = 0,
            instance: ?*anyopaque,
            icon: ?*anyopaque = null,
            cursor: ?*anyopaque = null,
            background: ?*anyopaque = null,
            menu_name: ?[*:0]const u16 = null,
            class_name: [*:0]const u16,
            small_icon: ?*anyopaque = null,
        };

        const PixelFormat = extern struct {
            size: u16 = @sizeOf(PixelFormat),
            version: u16 = 1,
            flags: u32 = 0,
            pixel_type: u8 = 0,
            color_bits: u8 = 0,
            unused: [16]u8 = @splat(0),
            depth_bits: u8 = 0,
            stencil_bits: u8 = 0,
            aux_buffers: u8 = 0,
            layer_type: u8 = 0,
            reserved: u8 = 0,
            layer_mask: u32 = 0,
            visible_mask: u32 = 0,
            damage_mask: u32 = 0,
        };

        extern "kernel32" fn GetModuleHandleW(name: ?[*:0]const u16) callconv(.winapi) ?*anyopaque;
        extern "user32" fn RegisterClassExW(class: *const WindowClass) callconv(.winapi) u16;
        extern "user32" fn CreateWindowExW(
            ex_style: u32,
            class_name: [*:0]const u16,
            title: [*:0]const u16,
            style: u32,
            x: i32,
            y: i32,
            width: i32,
            height: i32,
            parent: ?HWND,
            menu: ?*anyopaque,
            instance: ?*anyopaque,
            param: ?*anyopaque,
        ) callconv(.winapi) ?HWND;
        extern "user32" fn DestroyWindow(window: HWND) callconv(.winapi) i32;
        extern "user32" fn DefWindowProcW(window: ?HWND, message: u32, w: usize, l: isize) callconv(.winapi) isize;
        extern "user32" fn GetDC(window: ?HWND) callconv(.winapi) ?HDC;
        extern "user32" fn ReleaseDC(window: ?HWND, dc: HDC) callconv(.winapi) i32;
        extern "gdi32" fn ChoosePixelFormat(dc: HDC, format: *const PixelFormat) callconv(.winapi) i32;
        extern "gdi32" fn SetPixelFormat(dc: HDC, format: i32, descriptor: *const PixelFormat) callconv(.winapi) i32;
        extern "opengl32" fn wglCreateContext(dc: HDC) callconv(.winapi) ?HGLRC;
        extern "opengl32" fn wglDeleteContext(rc: HGLRC) callconv(.winapi) i32;
        extern "opengl32" fn wglMakeCurrent(dc: ?HDC, rc: ?HGLRC) callconv(.winapi) i32;
        extern "opengl32" fn wglGetProcAddress(name: [*:0]const u8) callconv(.winapi) ?opengl.Proc;

        const CreateContextAttribs = *const fn (HDC, ?HGLRC, [*]const i32) callconv(.winapi) ?HGLRC;
    };

    fn open() !Context {
        const class_name = std.unicode.utf8ToUtf16LeStringLiteral("FluxionGlBench");
        const instance = W.GetModuleHandleW(null);
        const class: W.WindowClass = .{ .procedure = &W.DefWindowProcW, .instance = instance, .class_name = class_name, .style = 0x0020 }; // CS_OWNDC
        if (W.RegisterClassExW(&class) == 0) return error.RegisterClassFailed;
        // WS_OVERLAPPEDWINDOW, never shown.
        const window = W.CreateWindowExW(0, class_name, class_name, 0x00CF0000, 0, 0, target_size, target_size, null, null, instance, null) orelse return error.CreateWindowFailed;
        errdefer _ = W.DestroyWindow(window);
        const dc = W.GetDC(window) orelse return error.NoDeviceContext;

        const pfd: W.PixelFormat = .{
            .flags = 0x4 | 0x20 | 0x1, // draw to window, OpenGL, double buffered
            .color_bits = 32,
            .depth_bits = 24,
            .stencil_bits = 8,
        };
        const format = W.ChoosePixelFormat(dc, &pfd);
        if (format == 0 or W.SetPixelFormat(dc, format, &pfd) == 0) return error.PixelFormatFailed;

        // An old-style context, only to find the call that makes a new one.
        const legacy = W.wglCreateContext(dc) orelse return error.NoContext;
        if (W.wglMakeCurrent(dc, legacy) == 0) return error.MakeCurrentFailed;
        const create: ?W.CreateContextAttribs = @ptrCast(getProcAddress("wglCreateContextAttribsARB"));
        _ = W.wglMakeCurrent(null, null);
        _ = W.wglDeleteContext(legacy);
        const make = create orelse return error.NoCreateContextAttribs;

        const attribs = [_]i32{
            0x2091, 3, // major
            0x2092, 3, // minor
            0x9126, 1, // core profile
            0,
        };
        const rc = make(dc, null, &attribs) orelse return error.NoCoreContext;
        if (W.wglMakeCurrent(dc, rc) == 0) return error.MakeCurrentFailed;
        return .{ .window = window, .dc = dc, .rc = rc };
    }

    fn close(self: *Context) void {
        _ = W.wglMakeCurrent(null, null);
        _ = W.wglDeleteContext(self.rc);
        _ = W.ReleaseDC(self.window, self.dc);
        _ = W.DestroyWindow(self.window);
    }

    /// `wglGetProcAddress`, with the 1, 2, 3 and -1 some drivers return for
    /// "not here" turned into null, so the chain goes on to the DLL.
    fn getProcAddress(name: [*:0]const u8) callconv(opengl.loader.system) ?opengl.Proc {
        const proc = W.wglGetProcAddress(name) orelse return null;
        const address = @intFromPtr(proc);
        if (address <= 3 or address == std.math.maxInt(usize)) return null;
        return proc;
    }
};

// -------------------------------------------------------------------------
// Timing and the fluxion-bench-v1 file
// -------------------------------------------------------------------------

const max_rounds = 64;
const min_round_ns = 30 * std.time.ns_per_ms;

const Options = struct {
    out_path: ?[]const u8 = null,
    only: ?[]const u8 = null,
    rounds: usize = 9,
};

/// How a case's figures are worked out from its per-operation time.
const Per = struct {
    /// Things done per operation, for `<unit_name>` a second. Zero: none.
    units: u64 = 0,
    unit_name: []const u8 = "",
};

/// A figure of the case's own, beyond the rates worked out from `Per`.
const Figure = struct { name: []const u8, value: f64 };

const Result = struct {
    name: []const u8,
    ns_median: u64,
    ns_p95: u64,
    iters: u64,
    bytes: u64,
    per: Per,
    figures: [4]Figure = undefined,
    figure_count: usize = 0,
};

const Bench = struct {
    io: Io,
    arena: Allocator,
    out: *Io.Writer,
    options: Options,
    /// The renderer and version strings, for `machine`.
    gpu: []const u8 = "",
    api_version: []const u8 = "",
    results: std.ArrayList(Result) = .empty,
    /// Whether the last `run` ran, rather than being left out by `--only`.
    last_ran: bool = false,

    fn header(self: *Bench) !void {
        try self.out.print("{s:<44}{s:>12}{s:>12}{s:>8}{s:>16}\n", .{ "case", "median", "p95", "spread", "rate" });
    }

    /// Times `case.run()`: once to warm up and size a round, then `rounds`
    /// rounds of at least 30 ms each. The result is per operation.
    fn run(self: *Bench, name: []const u8, case: anytype, per: Per) !void {
        self.last_ran = false;
        if (self.options.only) |o| if (std.mem.indexOf(u8, name, o) == null) return;
        const start = Io.Timestamp.now(self.io, .awake);
        try case.run();
        const once = @max(nanosSince(self.io, start), 1);
        const reps: u64 = @max(1, min_round_ns / once);

        var samples: [max_rounds]u64 = undefined;
        const rounds = self.options.rounds;
        for (samples[0..rounds]) |*sample| {
            const t = Io.Timestamp.now(self.io, .awake);
            for (0..reps) |_| try case.run();
            sample.* = nanosSince(self.io, t) / reps;
        }
        std.mem.sort(u64, samples[0..rounds], {}, std.sort.asc(u64));
        const p95_index = @min(rounds - 1, (rounds * 95 + 99) / 100 - 1);
        const r: Result = .{
            .name = name,
            .ns_median = @max(samples[rounds / 2], 1),
            .ns_p95 = samples[p95_index],
            .iters = reps * rounds,
            .bytes = case.bytes,
            .per = per,
        };
        try self.results.append(self.arena, r);
        self.last_ran = true;
        try self.print(r);
    }

    /// The last case's median, or zero if it was left out.
    fn lastMedian(self: *Bench) u64 {
        if (!self.last_ran) return 0;
        return self.results.items[self.results.items.len - 1].ns_median;
    }

    /// Adds a figure to the last case's `extra`, and prints it.
    fn figure(self: *Bench, name: []const u8, value: f64) void {
        if (!self.last_ran) return;
        const r = &self.results.items[self.results.items.len - 1];
        if (r.figure_count == r.figures.len) return;
        r.figures[r.figure_count] = .{ .name = name, .value = value };
        r.figure_count += 1;
        self.out.print("{s:<44}{s} = {d:.1}\n", .{ "", name, value }) catch {};
    }

    fn print(self: *Bench, r: Result) !void {
        try self.out.print("{s:<44}{d:>9.3} ms{d:>9.3} ms{d:>7.1}%", .{
            r.name, ms(r.ns_median), ms(r.ns_p95), spreadPct(r),
        });
        if (r.per.units != 0) try self.out.print("{d:>14.0} {s}", .{ rate(r), r.per.unit_name });
        if (r.bytes != 0) try self.out.print("{d:>9.2} GB/s", .{@as(f64, @floatFromInt(r.bytes)) / @as(f64, @floatFromInt(r.ns_median))});
        try self.out.writeAll("\n");
        try self.out.flush();
    }

    fn finish(self: *Bench, gpa: Allocator) !void {
        const path = self.options.out_path orelse return;
        var j: Io.Writer.Allocating = .init(gpa);
        defer j.deinit();
        const w = &j.writer;
        try w.print("{{\"schema\": \"fluxion-bench-v1\", \"lib\": \"{s}\", \"machine\": {{\"cpu\": \"{s}\", \"arch\": \"{s}\", \"os\": \"{s}\", \"gpus\": [", .{
            lib_name, builtin.cpu.model.name, @tagName(builtin.cpu.arch), @tagName(builtin.os.tag),
        });
        try writeJsonString(w, self.gpu);
        try w.writeAll("], \"gl_version\": ");
        try writeJsonString(w, self.api_version);
        try w.print("}}, \"optimize\": \"{s}\", \"rounds\": {d},\n \"results\": [\n", .{ @tagName(builtin.mode), self.options.rounds });
        for (self.results.items, 0..) |r, k| {
            try w.print("  {{\"lib\": \"{s}\", \"case\": \"{s}\", \"better\": \"lower\", \"ns_median\": {d}, \"ns_p95\": {d}, \"bytes\": {d}, \"iters\": {d}, \"extra\": {{\"spread_pct\": {d:.2}", .{
                lib_name, r.name, r.ns_median, r.ns_p95, r.bytes, r.iters, spreadPct(r),
            });
            if (r.per.units != 0) try w.print(", \"{s}\": {d:.0}", .{ r.per.unit_name, rate(r) });
            if (r.bytes != 0) try w.print(", \"gb_s\": {d:.3}", .{@as(f64, @floatFromInt(r.bytes)) / @as(f64, @floatFromInt(r.ns_median))});
            for (r.figures[0..r.figure_count]) |f| try w.print(", \"{s}\": {d:.1}", .{ f.name, f.value });
            try w.print("}}}}{s}\n", .{if (k + 1 < self.results.items.len) "," else ""});
        }
        try w.writeAll(" ]}\n");
        try Io.Dir.cwd().writeFile(self.io, .{ .sub_path = path, .data = j.written() });
        try self.out.print("wrote {s}\n", .{path});
    }
};

/// A driver's string, quoted, with anything JSON would need escaped left out.
fn writeJsonString(w: *Io.Writer, s: []const u8) !void {
    try w.writeByte('"');
    for (s) |ch| if (ch >= 0x20 and ch != '"' and ch != '\\') try w.writeByte(ch);
    try w.writeByte('"');
}

fn nanosSince(io: Io, start: Io.Timestamp) u64 {
    const elapsed = start.durationTo(Io.Timestamp.now(io, .awake));
    return @intCast(elapsed.nanoseconds);
}

fn ms(ns: u64) f64 {
    return @as(f64, @floatFromInt(ns)) / 1e6;
}

fn spreadPct(r: Result) f64 {
    const median: f64 = @floatFromInt(r.ns_median);
    return 100 * (@as(f64, @floatFromInt(r.ns_p95)) - median) / median;
}

fn rate(r: Result) f64 {
    return @as(f64, @floatFromInt(r.per.units)) / (@as(f64, @floatFromInt(r.ns_median)) / 1e9);
}
