/* SPDX-License-Identifier: BSL-1.0 */
/*
 * Fluxion GL, the C core: the entry points of OpenGL 3.3 core (4.x optional)
 * and OpenGL ES 2.0 (3.0 optional), found at run time through Fluxion Dyn,
 * with the context's version and extensions read as numbers and names.
 *
 * No context is created here: GLFW, SDL, EGL or the platform's own calls do
 * that, and hand back a get-proc-address this fills its table from.
 *
 *   fx_dyn_resolver r = {0};
 *   r.get_proc_address = (fx_dyn_get_proc_address)wglGetProcAddress;
 *   fx_dyn_open_system("opengl32.dll", &r.library);
 *   fx_gl_api gl;
 *   if (fx_gl_load(&gl, &r, NULL) != FX_DYN_OK) ...
 *   gl.clearColor(0.1f, 0.1f, 0.12f, 1);
 *   gl.clear(FX_GL_COLOR_BUFFER_BIT);
 *
 * Link fluxion_gl_static (or fluxion_gl with FX_GL_SHARED) and Fluxion Dyn.
 */
#ifndef FLUXION_GL_H
#define FLUXION_GL_H

#include <stddef.h>
#include <stdint.h>

#include "fluxion_basics.h"
#include "fluxion_dyn.h"

#if !defined(FX_GL_SHARED)
# define FX_GL_API
#elif defined(FX_GL_BUILD)
# define FX_GL_API FX_EXPORT
#else
# define FX_GL_API FX_IMPORT
#endif

#if defined(_WIN32) && !defined(_WIN64)
# define FX_GL_APIENTRY __stdcall
#else
# define FX_GL_APIENTRY
#endif

#ifdef __cplusplus
extern "C" {
#endif

#define FX_GL_ABI_VERSION 1

/* The Khronos types, spelled as Khronos spells them, so a program that also
 * includes the system's GL headers sees the same type twice and nothing worse. */
typedef unsigned int GLenum;
typedef unsigned int GLbitfield;
typedef unsigned char GLboolean;
typedef int GLint;
typedef unsigned int GLuint;
typedef int GLsizei;
typedef float GLfloat;
typedef double GLdouble;
typedef char GLchar;
typedef ptrdiff_t GLintptr;
typedef ptrdiff_t GLsizeiptr;
typedef uint64_t GLuint64;
typedef struct __GLsync *GLsync;
typedef void(FX_GL_APIENTRY *GLDEBUGPROC)(GLenum source, GLenum type, GLuint id, GLenum severity, GLsizei length,
                                          const GLchar *message, const void *userParam);

#include "fluxion_gl_tables.h"

FX_GL_API uint32_t fx_gl_abi_version(void);

/* Fill the table from resolver. FX_DYN_OK when every required command was
 * there; FX_DYN_SYMBOL_NOT_FOUND otherwise, with report->first_missing the
 * index (fx_gl_command_name says which). Optional commands absent are NULL. */
FX_GL_API fx_dyn_status fx_gl_load(fx_gl_api *api, const fx_dyn_resolver *resolver, fx_dyn_report *report);
FX_GL_API fx_dyn_status fx_gles_load(fx_gles_api *api, const fx_dyn_resolver *resolver, fx_dyn_report *report);
/* ES with extension suffixes ("OES", "EXT") tried after each plain name, for
 * an ES 2.0 driver that has a 3.0 command only as an extension. */
FX_GL_API fx_dyn_status fx_gles_load_suffixed(fx_gles_api *api, const fx_dyn_resolver *resolver,
                                              const char *const *suffixes, size_t suffix_count, fx_dyn_report *report);
/* The symbol of command index ("glClear"), or NULL past the end. */
FX_GL_API const char *fx_gl_command_name(size_t index);
FX_GL_API const char *fx_gles_command_name(size_t index);

/* The library the commands WGL and EGL will not hand out are exported by. */
FX_GL_API fx_dyn_status fx_gl_open_library(fx_dyn_handle *out);
FX_GL_API fx_dyn_status fx_gles_open_library(fx_dyn_handle *out);

/* ------------------------------------------------------------- versions */

typedef enum fx_gl_api_kind { FX_GL_DESKTOP = 0, FX_GL_ES = 1 } fx_gl_api_kind;

typedef struct fx_gl_version {
    uint32_t api; /* an fx_gl_api_kind */
    uint16_t major, minor;
    /* What follows the numbers: the vendor's own words. Points into the text. */
    const char *release;
    size_t release_len;
} fx_gl_version;

/* GL_VERSION as numbers: "4.6.0 NVIDIA 551.23", "OpenGL ES 3.2 Mesa". 0 when
 * there is no version in it, 1 when there is. */
FX_GL_API int fx_gl_version_parse(const char *text, size_t len, fx_gl_version *out);
/* GL_SHADING_LANGUAGE_VERSION: "4.60 NVIDIA", "OpenGL ES GLSL ES 3.20". */
FX_GL_API int fx_gl_glsl_parse(const char *text, size_t len, fx_gl_version *out);
/* The GLSL a context of this version takes, as a #version number (330, 100,
 * 300); 0 for a version with none. */
FX_GL_API uint32_t fx_gl_glsl_directive(const fx_gl_version *version);

/* ----------------------------------------------------------- extensions */

/* Is name in the space-separated list (GL_EXTENSIONS, or any such string)?
 * "GL_KHR_debug" and "KHR_debug" ask the same thing. */
FX_GL_API int fx_gl_extensions_has(const char *list, size_t list_len, const char *name, size_t name_len);
/* How many names are in it. */
FX_GL_API size_t fx_gl_extensions_count(const char *list, size_t list_len);
/* Does one reported name (one of glGetStringi's) answer to name? */
FX_GL_API int fx_gl_extension_matches(const char *token, size_t token_len, const char *name, size_t name_len);

#ifdef __cplusplus
}
#endif

#endif /* FLUXION_GL_H */
