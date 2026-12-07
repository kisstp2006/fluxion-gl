// SPDX-License-Identifier: BSL-1.0
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Fluxion.Gl;

/// <summary>Where a name becomes a pointer (fx_dyn_resolver): asked in order, the first answer wins.</summary>
[StructLayout(LayoutKind.Sequential)]
public unsafe struct Resolver
{
    public delegate* unmanaged<void*, byte*, nint> Resolve;
    public void* Context;
    /// <summary>wglGetProcAddress, eglGetProcAddress, SDL_GL_GetProcAddress.</summary>
    public delegate* unmanaged<byte*, nint> GetProcAddress;
    /// <summary>The library itself, for what get-proc-address will not hand out.</summary>
    public nint Library;
}

/// <summary>What a load found (fx_dyn_report).</summary>
[StructLayout(LayoutKind.Sequential)]
public struct LoadReport
{
    public nuint Requested, Loaded, Absent, Missing, FirstMissing;
}

/// <summary>A context's version (fx_gl_version).</summary>
[StructLayout(LayoutKind.Sequential)]
public unsafe struct GlVersion
{
    public uint Api;
    public ushort Major, Minor;
    public byte* Release;
    public nuint ReleaseLength;

    public bool IsEs => Api == 1;
    public bool AtLeast(int major, int minor) => Major > major || (Major == major && Minor >= minor);
}

public sealed class GlException(string message) : Exception(message);

/// <summary>Loading the tables, and reading what a context reports.</summary>
public static unsafe partial class Gl
{
    private const string Lib = "fluxion_gl";

    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial uint fx_gl_abi_version();
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial int fx_gl_load(GlApi* api, Resolver* resolver, LoadReport* report);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial int fx_gles_load(GlesApi* api, Resolver* resolver, LoadReport* report);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial byte* fx_gl_command_name(nuint index);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial byte* fx_gles_command_name(nuint index);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial int fx_gl_version_parse(byte* text, nuint length, GlVersion* version);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial int fx_gl_glsl_parse(byte* text, nuint length, GlVersion* version);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial uint fx_gl_glsl_directive(GlVersion* version);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial int fx_gl_extensions_has(byte* list, nuint listLength, byte* name, nuint nameLength);
    [LibraryImport(Lib)][UnmanagedCallConv(CallConvs = [typeof(CallConvCdecl)])] private static partial nuint fx_gl_extensions_count(byte* list, nuint listLength);

    public static uint AbiVersion => fx_gl_abi_version();

    /// <summary>Fill the desktop table; throws naming the first required command that was missing.</summary>
    public static LoadReport Load(ref GlApi api, Resolver resolver)
    {
        LoadReport report;
        int status;
        fixed (GlApi* a = &api) status = fx_gl_load(a, &resolver, &report);
        if (status != 0) throw new GlException("missing " + Marshal.PtrToStringUTF8((nint)fx_gl_command_name(report.FirstMissing)));
        return report;
    }

    /// <summary>Fill the OpenGL ES table.</summary>
    public static LoadReport Load(ref GlesApi api, Resolver resolver)
    {
        LoadReport report;
        int status;
        fixed (GlesApi* a = &api) status = fx_gles_load(a, &resolver, &report);
        if (status != 0) throw new GlException("missing " + Marshal.PtrToStringUTF8((nint)fx_gles_command_name(report.FirstMissing)));
        return report;
    }

    public static bool TryParseVersion(ReadOnlySpan<byte> text, out GlVersion version)
    {
        fixed (byte* t = text) fixed (GlVersion* v = &version) return fx_gl_version_parse(t, (nuint)text.Length, v) != 0;
    }

    public static bool TryParseGlsl(ReadOnlySpan<byte> text, out GlVersion version)
    {
        fixed (byte* t = text) fixed (GlVersion* v = &version) return fx_gl_glsl_parse(t, (nuint)text.Length, v) != 0;
    }

    /// <summary>The #version number a context of this version takes (330, 100, 300); 0 for none.</summary>
    public static uint GlslDirective(in GlVersion version)
    {
        fixed (GlVersion* v = &version) return fx_gl_glsl_directive(v);
    }

    /// <summary>Is name (with or without GL_) in the space-separated list?</summary>
    public static bool HasExtension(ReadOnlySpan<byte> list, ReadOnlySpan<byte> name)
    {
        fixed (byte* l = list) fixed (byte* n = name) return fx_gl_extensions_has(l, (nuint)list.Length, n, (nuint)name.Length) != 0;
    }

    public static int ExtensionCount(ReadOnlySpan<byte> list)
    {
        fixed (byte* l = list) return (int)fx_gl_extensions_count(l, (nuint)list.Length);
    }
}
