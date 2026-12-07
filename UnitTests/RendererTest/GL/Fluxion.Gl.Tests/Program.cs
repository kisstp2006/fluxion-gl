// SPDX-License-Identifier: BSL-1.0
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Fluxion.Gl;

static unsafe class Program
{
    static int checks;

    static void Check(bool condition, string what)
    {
        checks++;
        if (!condition) throw new Exception("check failed: " + what);
    }

    [UnmanagedCallersOnly] static void StandIn() { }
    [UnmanagedCallersOnly] static nint Answer(void* context, byte* name) => (nint)(delegate* unmanaged<void>)&StandIn;
    [UnmanagedCallersOnly] static nint RefuseClear(void* context, byte* name) =>
        Marshal.PtrToStringUTF8((nint)name) == "glClear" ? 0 : (nint)(delegate* unmanaged<void>)&StandIn;

    static int Main()
    {
        Check(Gl.AbiVersion == 1, "abi");
        var resolver = new Resolver { Resolve = &Answer };
        var gl = new GlApi();
        var report = Gl.Load(ref gl, resolver);
        Check(report.Loaded == report.Requested && report.Requested == 216, "loaded every command");
        Check((nint)gl.Clear == (nint)(delegate* unmanaged<void>)&StandIn, "clear filled");
        var es = new GlesApi();
        Check(Gl.Load(ref es, resolver).Loaded == 195, "es");
        try { Gl.Load(ref gl, new Resolver { Resolve = &RefuseClear }); Check(false, "missing clear"); }
        catch (GlException e) { Check(e.Message.Contains("glClear"), "names the command"); }

        Check(Gl.TryParseVersion("4.6.0 NVIDIA 551.23"u8, out var v) && v.Major == 4 && v.Minor == 6 && v.ReleaseLength == 13, "version");
        Check(Gl.TryParseVersion("OpenGL ES 3.2 Mesa"u8, out v) && v.IsEs && Gl.GlslDirective(v) == 320, "es version");
        Check(!Gl.TryParseVersion("garbage"u8, out _), "no version");
        Check(Gl.TryParseGlsl("4.60 NVIDIA"u8, out v) && v.Minor == 60, "glsl");
        Check(Gl.HasExtension("GL_ARB_debug_output GL_KHR_debug"u8, "KHR_debug"u8), "extension");
        Check(!Gl.HasExtension("GL_ARB_debug_output GL_KHR_debug"u8, "GL_KHR"u8), "not a prefix");
        Check(Gl.ExtensionCount(" GL_A  GL_B "u8) == 2, "count");
        Check(GlEnum.TRIANGLES == 4 && GlEnum.COLOR_BUFFER_BIT == 0x4000, "tokens");

        Console.WriteLine($"Fluxion.Gl: {checks} checks passed");
        return 0;
    }
}
