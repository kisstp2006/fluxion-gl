// SPDX-License-Identifier: BSL-1.0
<*
 Fluxion GL for C3: the OpenGL and OpenGL ES entry points, filled at run time
 through the C core (../fluxion_gl.h). The tables and tokens are in
 fluxion_gl_tables.c3, generated. Link fluxion_gl_static and
 fluxion_dyn_static (`zig build native`), or the shared fluxion_gl.

 ```c3
 import fluxion::renderergl;

 renderergl::GlApi gl;
 renderergl::Resolver r = { .get_proc_address = &wglGetProcAddress };
 renderergl::load(&gl, &r)!;
 gl.clear(renderergl::COLOR_BUFFER_BIT);
 ```
*>
module fluxion::renderergl;

const uint ABI_VERSION = 1;
const CInt DESKTOP = 0;
const CInt ES = 1;

alias ResolveFn = fn void*(void* context, ZString name);
alias GetProcAddressFn = fn void*(ZString name);

<* fx_dyn_resolver: asked in order, the first answer wins. *>
struct Resolver
{
	ResolveFn resolve;
	void* context;
	GetProcAddressFn get_proc_address;
	void* library;
}

<* fx_dyn_report *>
struct Report
{
	usz requested;
	usz loaded;
	usz absent;
	usz missing;
	usz first_missing;
}

<* fx_gl_version *>
struct Version
{
	uint api;
	ushort major;
	ushort minor;
	char* release;
	usz release_len;
}

extern fn uint fx_gl_abi_version();
extern fn CInt fx_gl_load(GlApi* api, Resolver* resolver, Report* report);
extern fn CInt fx_gles_load(GlesApi* api, Resolver* resolver, Report* report);
extern fn CInt fx_gles_load_suffixed(GlesApi* api, Resolver* resolver, ZString* suffixes, usz count, Report* report);
extern fn ZString fx_gl_command_name(usz index);
extern fn ZString fx_gles_command_name(usz index);
extern fn CInt fx_gl_version_parse(char* text, usz len, Version* out);
extern fn CInt fx_gl_glsl_parse(char* text, usz len, Version* out);
extern fn uint fx_gl_glsl_directive(Version* version);
extern fn CInt fx_gl_extensions_has(char* list, usz list_len, char* name, usz name_len);
extern fn usz fx_gl_extensions_count(char* list, usz list_len);

excuse { COMMAND_MISSING, NO_VERSION }

<*
 Fill the desktop table; COMMAND_MISSING names nothing, report does.
*>
fn void? load(GlApi* api, Resolver* resolver, Report* report = null)
{
	if (fx_gl_load(api, resolver, report) != 0) return COMMAND_MISSING~;
}

fn void? load_es(GlesApi* api, Resolver* resolver, Report* report = null)
{
	if (fx_gles_load(api, resolver, report) != 0) return COMMAND_MISSING~;
}

fn Version? parse_version(String text)
{
	Version v;
	if (!fx_gl_version_parse(text.ptr, text.len, &v)) return NO_VERSION~;
	return v;
}

fn Version? parse_glsl(String text)
{
	Version v;
	if (!fx_gl_glsl_parse(text.ptr, text.len, &v)) return NO_VERSION~;
	return v;
}

fn uint Version.directive(&self) => fx_gl_glsl_directive(self);
fn bool Version.at_least(&self, ushort major, ushort minor) => self.major > major || (self.major == major && self.minor >= minor);

fn bool has_extension(String list, String name) => fx_gl_extensions_has(list.ptr, list.len, name.ptr, name.len) != 0;
fn usz extension_count(String list) => fx_gl_extensions_count(list.ptr, list.len);
