/* SPDX-License-Identifier: CC0-1.0 */
/* zig build bench [-- --out gl.json --rounds N]: loading the table and reading
   the context on this machine's OpenGL, through WGL. Each case runs once to
   size a round of at least 30 ms, then N rounds; the median of those is the
   result, per operation. Written as fluxion-bench-v1 when asked. */
#include "fluxion_gl.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if !defined(_WIN32)
int main(void) {
    puts("this bench makes its OpenGL context through WGL, so it runs on Windows only");
    return 1;
}
#else
#define WIN32_LEAN_AND_MEAN
#include <windows.h>

typedef struct result { const char *name; double median, p95; } result;
static result results[8];
static int result_count;
static int rounds = 15;

static double now_ns(void) {
    static LARGE_INTEGER freq;
    LARGE_INTEGER t;
    if (!freq.QuadPart) QueryPerformanceFrequency(&freq);
    QueryPerformanceCounter(&t);
    return (double)t.QuadPart * 1e9 / (double)freq.QuadPart;
}

static int compare(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return x < y ? -1 : x > y;
}

static void run(const char *name, void (*fn)(void *), void *state) {
    double start = now_ns();
    fn(state);
    double once = now_ns() - start;
    long reps = once >= 30e6 ? 1 : (long)(30e6 / (once > 1 ? once : 1));
    double samples[64];
    for (int r = 0; r < rounds; r++) {
        double t = now_ns();
        for (long i = 0; i < reps; i++) fn(state);
        samples[r] = (now_ns() - t) / (double)reps;
    }
    qsort(samples, (size_t)rounds, sizeof samples[0], compare);
    int p95 = (rounds * 95 + 99) / 100 - 1;
    results[result_count++] = (result){name, samples[rounds / 2], samples[p95 < rounds ? p95 : rounds - 1]};
    printf("%-44s%12.0f ns%12.0f ns\n", name, samples[rounds / 2], samples[p95]);
}

static fx_dyn_resolver resolver;
static fx_gl_api api;

static void load_table(void *state) {
    (void)state;
    fx_gl_load(&api, &resolver, NULL);
}

static void extension_names(void *state) {
    const char **names = state;
    GLint total = 0;
    api.getIntegerv(FX_GL_NUM_EXTENSIONS, &total);
    size_t found = 0, bytes = 0;
    for (GLuint i = 0; i < (GLuint)total && found < 1024; i++) {
        const char *name = api.getStringi(FX_GL_EXTENSIONS, i);
        if (!name) continue;
        bytes += strlen(name);
        names[found++] = name;
    }
    if (!found || !bytes) abort();
}

static void parse_version(void *state) {
    const char *text = state;
    fx_gl_version v;
    if (!fx_gl_version_parse(text, strlen(text), &v)) abort();
}

static fx_dyn_proc wgl_get(const char *name) { return (fx_dyn_proc)wglGetProcAddress(name); }

int main(int argc, char **argv) {
    const char *out_path = NULL;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--out") && i + 1 < argc) out_path = argv[++i];
        else if (!strcmp(argv[i], "--rounds") && i + 1 < argc) rounds = atoi(argv[++i]);
    }
    if (rounds < 1) rounds = 1;
    if (rounds > 64) rounds = 64;

    WNDCLASSA wc;
    memset(&wc, 0, sizeof wc);
    wc.lpfnWndProc = DefWindowProcA;
    wc.hInstance = GetModuleHandleA(NULL);
    wc.lpszClassName = "fluxion-gl-bench";
    RegisterClassA(&wc);
    HWND window = CreateWindowA(wc.lpszClassName, "", WS_OVERLAPPEDWINDOW, 0, 0, 256, 256, NULL, NULL, wc.hInstance, NULL);
    HDC dc = GetDC(window);
    PIXELFORMATDESCRIPTOR pfd;
    memset(&pfd, 0, sizeof pfd);
    pfd.nSize = sizeof pfd;
    pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA;
    pfd.cColorBits = 32;
    SetPixelFormat(dc, ChoosePixelFormat(dc, &pfd), &pfd);
    HGLRC context = wglCreateContext(dc);
    if (!context || !wglMakeCurrent(dc, context)) {
        puts("no OpenGL context");
        return 1;
    }

    resolver.get_proc_address = wgl_get;
    if (fx_gl_open_library(&resolver.library) != FX_DYN_OK || fx_gl_load(&api, &resolver, NULL) != FX_DYN_OK) {
        puts("the GL 3.3 table did not load");
        return 1;
    }
    printf("%s\nOpenGL %s\n", (const char *)api.getString(FX_GL_RENDERER), (const char *)api.getString(FX_GL_VERSION));

    static const char *names[1024];
    run("load-table-gl33", load_table, NULL);
    run("extension-names", extension_names, (void *)names);
    run("version-parse", parse_version, (void *)api.getString(FX_GL_VERSION));

    if (out_path) {
        FILE *f = fopen(out_path, "w");
        if (!f) return 1;
        fprintf(f, "{\"schema\": \"fluxion-bench-v1\", \"lib\": \"gl\", \"rounds\": %d,\n \"results\": [\n", rounds);
        for (int i = 0; i < result_count; i++)
            fprintf(f, "  {\"lib\": \"gl\", \"case\": \"%s\", \"better\": \"lower\", \"ns_median\": %.0f, \"ns_p95\": %.0f}%s\n",
                    results[i].name, results[i].median, results[i].p95, i + 1 < result_count ? "," : "");
        fputs(" ]}\n", f);
        fclose(f);
        printf("wrote %s\n", out_path);
    }
    wglMakeCurrent(NULL, NULL);
    wglDeleteContext(context);
    ReleaseDC(window, dc);
    DestroyWindow(window);
    fx_dyn_close(resolver.library);
    return 0;
}
#endif
