/* SPDX-License-Identifier: BSL-1.0 */
#include "fluxion_gl.h"

#include "fluxion_gl_tables.inc"

_Static_assert(sizeof(fx_gl_api) == FX_GL_COMMAND_COUNT * sizeof(fx_dyn_proc), "one pointer per command");
_Static_assert(sizeof(fx_gles_api) == FX_GLES_COMMAND_COUNT * sizeof(fx_dyn_proc), "one pointer per command");

FX_GL_API uint32_t fx_gl_abi_version(void) { return FX_GL_ABI_VERSION; }

FX_GL_API fx_dyn_status fx_gl_load(fx_gl_api *api, const fx_dyn_resolver *resolver, fx_dyn_report *report) {
#if defined(_WIN32)
    /* With both a get-proc-address and the library, each command goes
     * straight to the one that has it: the 1.1 commands to opengl32.dll,
     * which exports them, and the rest to the driver. Asking the driver first
     * would make 52 calls into it that can only fail. */
    if (resolver && resolver->get_proc_address && resolver->library && !resolver->resolve) {
        fx_dyn_proc *table = (fx_dyn_proc *)(void *)api;
        fx_dyn_resolver driver = *resolver;
        driver.library = NULL;
        fx_dyn_report r = {FX_GL_COMMAND_COUNT, 0, 0, 0, FX_DYN_NONE};
        for (size_t i = 0; i < FX_GL_COMMAND_COUNT; i++) {
            const char *name = fx_gl_entries[i].names[0];
            fx_dyn_proc p = fx_gl_library_first[i] ? fx_dyn_symbol(resolver->library, name) : fx_dyn_resolve(&driver, name);
            if (!p) p = fx_dyn_resolve(resolver, name);
            if (p) {
                table[i] = p;
                r.loaded++;
            } else if (fx_gl_entries[i].optional) {
                table[i] = NULL;
                r.absent++;
            } else if (!r.missing++) {
                r.first_missing = i;
            }
        }
        if (report) *report = r;
        return r.missing ? FX_DYN_SYMBOL_NOT_FOUND : FX_DYN_OK;
    }
#endif
    return fx_dyn_load(resolver, fx_gl_entries, FX_GL_COMMAND_COUNT, (fx_dyn_proc *)(void *)api, report);
}

FX_GL_API fx_dyn_status fx_gles_load(fx_gles_api *api, const fx_dyn_resolver *resolver, fx_dyn_report *report) {
    return fx_dyn_load(resolver, fx_gles_entries, FX_GLES_COMMAND_COUNT, (fx_dyn_proc *)(void *)api, report);
}

FX_GL_API fx_dyn_status fx_gles_load_suffixed(fx_gles_api *api, const fx_dyn_resolver *resolver,
                                              const char *const *suffixes, size_t suffix_count, fx_dyn_report *report) {
    fx_dyn_naming naming = {"gl", suffixes, suffix_count, 0, 0};
    return fx_dyn_load_fields(resolver, fx_gles_fields, FX_GLES_COMMAND_COUNT, &naming, (fx_dyn_proc *)(void *)api,
                              report);
}

FX_GL_API const char *fx_gl_command_name(size_t index) {
    return index < FX_GL_COMMAND_COUNT ? fx_gl_entries[index].names[0] : NULL;
}

FX_GL_API const char *fx_gles_command_name(size_t index) {
    return index < FX_GLES_COMMAND_COUNT ? fx_gles_entries[index].names[0] : NULL;
}

FX_GL_API fx_dyn_status fx_gl_open_library(fx_dyn_handle *out) {
#if defined(_WIN32)
    return fx_dyn_open_system("opengl32.dll", out);
#elif defined(__APPLE__)
    static const char *const names[] = {"/System/Library/Frameworks/OpenGL.framework/OpenGL"};
    return fx_dyn_open_any(names, 1, FX_DYN_SEARCH_DEFAULT, out, NULL);
#else
    static const char *const names[] = {"libGL.so.1", "libGL.so"};
    return fx_dyn_open_any(names, 2, FX_DYN_SEARCH_DEFAULT, out, NULL);
#endif
}

FX_GL_API fx_dyn_status fx_gles_open_library(fx_dyn_handle *out) {
#if defined(_WIN32)
    static const char *const names[] = {"libGLESv2.dll", "GLESv2.dll"};
    return fx_dyn_open_any(names, 2, FX_DYN_SEARCH_DEFAULT, out, NULL);
#elif defined(__APPLE__)
    static const char *const names[] = {"libGLESv2.dylib"};
    return fx_dyn_open_any(names, 1, FX_DYN_SEARCH_DEFAULT, out, NULL);
#else
    static const char *const names[] = {"libGLESv2.so.2", "libGLESv2.so"};
    return fx_dyn_open_any(names, 2, FX_DYN_SEARCH_DEFAULT, out, NULL);
#endif
}

/* ------------------------------------------------------------- versions */

static int is_digit(char c) { return c >= '0' && c <= '9'; }
static int is_blank(char c) { return c == ' ' || c == '\t'; }

static void trim(const char **p, size_t *len) {
    while (*len && is_blank(**p)) (*p)++, (*len)--;
    while (*len && is_blank((*p)[*len - 1])) (*len)--;
}

static int starts(const char *p, size_t len, const char *prefix, size_t n) {
    if (len < n) return 0;
    for (size_t i = 0; i < n; i++)
        if (p[i] != prefix[i]) return 0;
    return 1;
}

/* A saturating number; how many digits it took, 0 for none. */
static size_t number(const char *p, size_t len, uint16_t *value) {
    uint32_t v = 0;
    size_t i = 0;
    for (; i < len && is_digit(p[i]); i++) {
        v = v * 10 + (uint32_t)(p[i] - '0');
        if (v > 0xFFFF) v = 0xFFFF;
    }
    *value = (uint16_t)v;
    return i;
}

static void set_release(fx_gl_version *out, const char *p, size_t len) {
    trim(&p, &len);
    out->release = p;
    out->release_len = len;
}

FX_GL_API int fx_gl_version_parse(const char *text, size_t len, fx_gl_version *out) {
    const char *p = text;
    trim(&p, &len);
    uint32_t api = FX_GL_DESKTOP;
    static const char *const prefixes[] = {"OpenGL ES-CM ", "OpenGL ES-CL ", "OpenGL ES "};
    for (int i = 0; i < 3; i++) {
        size_t n = i < 2 ? 13 : 10;
        if (starts(p, len, prefixes[i], n)) {
            api = FX_GL_ES;
            p += n, len -= n;
            while (len && *p == ' ') p++, len--;
            break;
        }
    }
    uint16_t major, minor, ignored;
    size_t d = number(p, len, &major);
    if (!d || d == len || p[d] != '.') return 0;
    p += d + 1, len -= d + 1;
    d = number(p, len, &minor);
    if (!d) return 0;
    p += d, len -= d;
    /* A third number is the vendor's release, part of the tail. */
    if (len > 1 && p[0] == '.' && is_digit(p[1])) {
        d = number(p + 1, len - 1, &ignored);
        p += d + 1, len -= d + 1;
    }
    out->api = api, out->major = major, out->minor = minor;
    set_release(out, p, len);
    return 1;
}

FX_GL_API int fx_gl_glsl_parse(const char *text, size_t len, fx_gl_version *out) {
    const char *p = text;
    trim(&p, &len);
    uint32_t api = FX_GL_DESKTOP;
    if (starts(p, len, "OpenGL ES GLSL ES ", 18)) {
        api = FX_GL_ES;
        p += 18, len -= 18;
        while (len && *p == ' ') p++, len--;
    }
    uint16_t major, minor;
    size_t d = number(p, len, &major);
    if (!d || d == len || p[d] != '.') return 0;
    p += d + 1, len -= d + 1;
    d = number(p, len, &minor);
    if (!d) return 0;
    out->api = api, out->major = major, out->minor = d == 1 ? (uint16_t)(minor * 10) : minor;
    set_release(out, p + d, len - d);
    return 1;
}

FX_GL_API uint32_t fx_gl_glsl_directive(const fx_gl_version *v) {
    uint32_t major = v->major, minor = v->minor;
    if (major < 2) return 0;
    if (v->api == FX_GL_ES) return major == 2 ? 100 : major * 100 + minor * 10;
    if (major == 2) return minor == 0 ? 110 : 120;
    if (major == 3) return minor == 0 ? 130 : minor == 1 ? 140 : minor == 2 ? 150 : 330;
    return major * 100 + minor * 10;
}

/* ----------------------------------------------------------- extensions */

FX_GL_API int fx_gl_extension_matches(const char *token, size_t token_len, const char *name, size_t name_len) {
    /* The GL_ prefix is optional on either side. */
    if (starts(token, token_len, "GL_", 3)) token += 3, token_len -= 3;
    if (starts(name, name_len, "GL_", 3)) name += 3, name_len -= 3;
    if (token_len != name_len) return 0;
    for (size_t i = 0; i < name_len; i++)
        if (token[i] != name[i]) return 0;
    return 1;
}

static int is_space(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }

FX_GL_API int fx_gl_extensions_has(const char *list, size_t list_len, const char *name, size_t name_len) {
    size_t i = 0;
    while (i < list_len) {
        while (i < list_len && is_space(list[i])) i++;
        size_t start = i;
        while (i < list_len && !is_space(list[i])) i++;
        if (i > start && fx_gl_extension_matches(list + start, i - start, name, name_len)) return 1;
    }
    return 0;
}

FX_GL_API size_t fx_gl_extensions_count(const char *list, size_t list_len) {
    size_t n = 0, i = 0;
    while (i < list_len) {
        while (i < list_len && is_space(list[i])) i++;
        if (i == list_len) break;
        n++;
        while (i < list_len && !is_space(list[i])) i++;
    }
    return n;
}
