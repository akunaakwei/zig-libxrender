const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const linkage = b.option(std.builtin.LinkMode, "linkage", "Linkage type for the library") orelse .static;
    const pic = b.option(bool, "pic", "Enable PIC") orelse (if (linkage == .dynamic) true else null);

    const xrender_dep = b.dependency("xrender", .{});
    const xorgproto_dep = b.dependency("xorgproto", .{
        .target = target,
        .optimize = optimize,
    });
    const xorgproto = xorgproto_dep.artifact("xorgproto");
    const x11_dep = b.dependency("x11", .{
        .target = target,
        .optimize = optimize,
        .linkage = linkage,
        .pic = pic,
    });
    const x11 = x11_dep.artifact("x11");

    const mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .pic = pic,
    });
    mod.linkLibrary(xorgproto);
    mod.linkLibrary(x11);
    mod.addIncludePath(xrender_dep.path("include/X11/extensions"));
    mod.addCSourceFiles(.{
        .root = xrender_dep.path("src"),
        .files = &sources,
    });

    const lib = b.addLibrary(.{
        .name = "xrender",
        .root_module = mod,
        .linkage = linkage,
    });
    lib.installHeadersDirectory(xrender_dep.path("include"), ".", .{});
    b.installArtifact(lib);
}

const sources = .{
    "AddTrap.c",
    "Color.c",
    "Composite.c",
    "Cursor.c",
    "FillRect.c",
    "FillRects.c",
    "Filter.c",
    "Glyph.c",
    "Picture.c",
    "Poly.c",
    "Trap.c",
    "Tri.c",
    "Xrender.c",
};
