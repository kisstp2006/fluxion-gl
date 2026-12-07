/* SPDX-License-Identifier: BSL-1.0 */
/* The C API from C: tables filled from a resolver that answers what it is
   told to, versions and extensions parsed from what drivers report. */
#include "fluxion_test.h"
#include "fluxion_gl.h"

#include <string.h>

static void stand_in(void) {}

/* Answers every name except those starting with the context's prefix. */
static fx_dyn_proc answer(void *context, const char *name) {
    const char *refuse = context;
    if (refuse && strncmp(name, refuse, strlen(refuse)) == 0) return NULL;
    return stand_in;
}

static int version(const char *text, unsigned api, unsigned major, unsigned minor, const char *release) {
    fx_gl_version v;
    if (!fx_gl_version_parse(text, strlen(text), &v)) return 0;
    return v.api == api && v.major == major && v.minor == minor && v.release_len == strlen(release) &&
           memcmp(v.release, release, v.release_len) == 0;
}

int main(void) {
    FX_CHECK(fx_gl_abi_version() == FX_GL_ABI_VERSION);
    FX_CHECK(strcmp(fx_gl_command_name(0), "glGetString") == 0);
    FX_CHECK(fx_gl_command_name(FX_GL_COMMAND_COUNT) == NULL);

    fx_dyn_resolver r = {0};
    r.resolve = answer;
    fx_gl_api gl;
    fx_dyn_report report;
    FX_CHECK(fx_gl_load(&gl, &r, &report) == FX_DYN_OK);
    FX_CHECK(report.loaded == FX_GL_COMMAND_COUNT && (void *)gl.clear == (void *)stand_in);

    /* A driver without glTexStorage*: optional, so NULL and still OK. */
    r.context = "glTexStorage";
    FX_CHECK(fx_gl_load(&gl, &r, &report) == FX_DYN_OK && gl.texStorage2D == NULL && report.absent == 2);
    /* Without glClear: required, so named. */
    r.context = "glClear";
    FX_CHECK(fx_gl_load(&gl, &r, &report) == FX_DYN_SYMBOL_NOT_FOUND);
    FX_CHECK(report.missing > 0 && strncmp(fx_gl_command_name(report.first_missing), "glClear", 7) == 0);

    fx_gles_api es;
    r.context = NULL;
    FX_CHECK(fx_gles_load(&es, &r, &report) == FX_DYN_OK && report.loaded == FX_GLES_COMMAND_COUNT);
    static const char *const oes[] = {"OES"};
    FX_CHECK(fx_gles_load_suffixed(&es, &r, oes, 1, &report) == FX_DYN_OK);

    FX_CHECK(version("4.6.0 NVIDIA 551.23", FX_GL_DESKTOP, 4, 6, "NVIDIA 551.23"));
    FX_CHECK(version("3.3 (Core Profile) Mesa 23.0", FX_GL_DESKTOP, 3, 3, "(Core Profile) Mesa 23.0"));
    FX_CHECK(version("OpenGL ES 3.2 Mesa", FX_GL_ES, 3, 2, "Mesa"));
    FX_CHECK(version("OpenGL ES-CM 1.1", FX_GL_ES, 1, 1, ""));
    fx_gl_version v;
    FX_CHECK(!fx_gl_version_parse("garbage", 7, &v));
    FX_CHECK(!fx_gl_version_parse("4", 1, &v));

    FX_CHECK(fx_gl_glsl_parse("4.60 NVIDIA", 11, &v) && v.major == 4 && v.minor == 60);
    FX_CHECK(fx_gl_glsl_parse("OpenGL ES GLSL ES 3.20", 22, &v) && v.api == FX_GL_ES && v.minor == 20);
    FX_CHECK(fx_gl_glsl_parse("1.5", 3, &v) && v.minor == 50);
    fx_gl_version_parse("3.3", 3, &v);
    FX_CHECK(fx_gl_glsl_directive(&v) == 330);
    fx_gl_version_parse("OpenGL ES 2.0", 13, &v);
    FX_CHECK(fx_gl_glsl_directive(&v) == 100);
    fx_gl_version_parse("3.1", 3, &v);
    FX_CHECK(fx_gl_glsl_directive(&v) == 140);

    const char *list = "GL_ARB_debug_output GL_ARB_texture_storage GL_EXT_texture_filter_anisotropic GL_KHR_debug";
    size_t len = strlen(list);
    FX_CHECK(fx_gl_extensions_has(list, len, "GL_KHR_debug", 12));
    FX_CHECK(fx_gl_extensions_has(list, len, "KHR_debug", 9));
    FX_CHECK(!fx_gl_extensions_has(list, len, "GL_KHR", 6));
    FX_CHECK(!fx_gl_extensions_has(list, len, "debug", 5));
    FX_CHECK(fx_gl_extensions_count(list, len) == 4);
    FX_CHECK(fx_gl_extensions_count("  ", 2) == 0);
    FX_CHECK(FX_GL_TRIANGLES == 0x4 && FX_GL_COLOR_BUFFER_BIT == 0x4000);
    return fx_test_result("fluxion_gl C API");
}
