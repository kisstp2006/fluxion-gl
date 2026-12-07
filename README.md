# Fluxion GL

The entry points of OpenGL 3.3 core (4.x optional) and OpenGL ES 2.0 (3.0
optional), found at run time. A C core with a C3 module and a C# layer over
it; the loading itself is [Fluxion Dyn](https://github.com/kisstp2006/fluxion-dyn).

There is no context creation here: GLFW, SDL, EGL or the platform's own calls
do that, and hand back a get-proc-address this fills its table from. Nothing
here allocates: a table is a struct the caller owns.

| Call | What it does |
| --- | --- |
| `fx_gl_load`, `fx_gles_load` | Fill the table. A command without `?`/optional that is missing is named (`report.first_missing`, `fx_gl_command_name`); an optional one is `NULL`. |
| `fx_gles_load_suffixed` | The same, trying `OES`/`EXT` names after each plain one. |
| `fx_gl_open_library` | The library the commands WGL and EGL will not hand out are exported by (`opengl32.dll`, `libGL.so.1`). |
| `fx_gl_version_parse`, `fx_gl_glsl_parse` | `GL_VERSION` and `GL_SHADING_LANGUAGE_VERSION` as numbers; `fx_gl_glsl_directive` is the `#version` a context takes. |
| `fx_gl_extensions_has`, `fx_gl_extensions_count` | The extension string searched without allocating, `GL_` prefix optional. |
| `FX_GL_*` | The 487 tokens the commands take. |

```c
fx_dyn_resolver r = {0};
r.get_proc_address = (fx_dyn_get_proc_address)wglGetProcAddress;
fx_gl_open_library(&r.library);
fx_gl_api gl;
if (fx_gl_load(&gl, &r, NULL) != FX_DYN_OK) { /* too old a context */ }
gl.clearColor(0.1f, 0.1f, 0.12f, 1);
gl.clear(FX_GL_COLOR_BUFFER_BIT);
```

On Windows, with both a get-proc-address and the library, each command goes
straight to the one that has it: the 52 OpenGL 1.1 commands to `opengl32.dll`,
the rest to the driver. That makes loading the 3.3 table 11-18% faster than the
Zig library this replaced, which asked the driver first for everything.

The tables and tokens are generated: `Tools/gl_commands.spec` and
`Tools/gl_enums.spec` are the source, `python Tools/gen_gl.py` writes the C
header, the C table, the C3 module and the C# structs from them.

## Layout

| Folder | What is in it |
| --- | --- |
| `Code/RendererGL/` | The C header (`fluxion_gl.h`, and `fluxion_gl_tables.h`, generated), the core (`Implementation/`), the C3 module (`C3/`) and the C# layer (`Managed/Fluxion.Gl/`). |
| `UnitTests/RendererTest/GL/` | The C, C3 and C# tests. |
| `Tools/` | The spec files and the generator; the benchmark (`Tools/Bench/`). |

## Build

```bash
zig build test                    # the C API's tests
zig build native                  # fluxion_gl (shared, with the loader inside), fluxion_gl_static, fluxion_dyn_static
zig build test-c3 -Dc3c=<c3c>     # the C3 module
zig build test-managed            # the C# layer (.NET 10)
zig build bench [-- --out gl.json]   # loading the table, the extensions and the version, on this machine (Windows)
```

The Zig API (`src/`) was replaced by this C core on 2026-12-07; a Zig program
uses the C header (`@cImport` or `addTranslateC`). Versions up to 0.3 are the
Zig library.

## License


`SPDX-License-Identifier: BSL-1.0`

[Boost Software License 1.0](LICENSE) - permissive, and short enough to read
in a minute: use it, change it, ship it, in anything. The one obligation is
that the copyright notice and the licence text travel with the *source*; a
binary built from it carries nothing, which is the difference from MIT and
BSD and the reason this is the usual choice for a library that ends up
compiled into somebody else's program.

Fluxion libraries are licensed by layer: the foundation is CC0, the engine
infrastructure this one belongs to is BSL-1.0, and what builds on top of it
is BSD.
