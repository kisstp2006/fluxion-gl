// SPDX-License-Identifier: BSL-1.0
// The C3 module: a table filled from a resolver that answers every name,
// versions and extensions. Run with `zig build test-c3 -Dc3c=<path to c3c>`.
module fluxion::renderergl::tests;
import fluxion::renderergl;
import std::core::test;

fn void stand_in() {}
fn void* answer(void* context, ZString name) => &stand_in;

fn void fills_the_table() @test
{
	renderergl::GlApi gl;
	renderergl::Resolver r = { .resolve = &answer };
	renderergl::Report report;
	renderergl::load(&gl, &r, &report)!!;
	assert(report.loaded == report.requested);
	assert((void*)gl.clear == (void*)&stand_in);
	renderergl::GlesApi es;
	renderergl::load_es(&es, &r)!!;
}

fn void reads_what_drivers_report() @test
{
	renderergl::Version v = renderergl::parse_version("4.6.0 NVIDIA 551.23")!!;
	assert(v.major == 4 && v.minor == 6 && v.release_len == 13);
	assert(renderergl::parse_version("3.3")!!.directive() == 330);
	assert(renderergl::parse_glsl("OpenGL ES GLSL ES 3.20")!!.api == renderergl::ES);
	test::@error(renderergl::parse_version("garbage"), renderergl::NO_VERSION);
	assert(renderergl::has_extension("GL_ARB_debug_output GL_KHR_debug", "KHR_debug"));
	assert(!renderergl::has_extension("GL_ARB_debug_output GL_KHR_debug", "GL_KHR"));
	assert(renderergl::extension_count(" GL_A  GL_B ") == 2);
	assert(renderergl::TRIANGLES == 4);
}
