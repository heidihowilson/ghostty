//! GhosttyFrameData generates a compressed file and zig module which contains (and exposes) the
//! Ghostty animation frames for use in `ghostty +boo`
const GhosttyFrameData = @This();

const std = @import("std");
const DistResource = @import("GhosttyDist.zig").Resource;

/// The output path for the compressed framedata zig file
output: std.Build.LazyPath,

pub fn init(b: *std.Build) !GhosttyFrameData {
    const dist = distResources(b);

    // Generate the Zig source file that embeds the compressed data
    const wf = b.addWriteFiles();
    _ = wf.addCopyFile(dist.framedata.generated, "framedata.compressed");
    const zig_file = wf.add("framedata.zig",
        \\//! This file is auto-generated. Do not edit.
        \\
        \\pub const compressed = @embedFile("framedata.compressed");
        \\
    );

    return .{ .output = zig_file };
}

/// Add the "framedata" import.
pub fn addImport(self: *const GhosttyFrameData, step: *std.Build.Step.Compile) void {
    self.output.addStepDependencies(&step.step);
    step.root_module.addAnonymousImport("framedata", .{
        .root_source_file = self.output,
    });
}

/// Creates the framedata resources that can be prebuilt for our dist build.
pub fn distResources(b: *std.Build) struct {
    framedata: DistResource,
} {
    return .{
        .framedata = .{
            .dist = "src/build/framegen/framedata.compressed",
            .generated = b.path("src/build/framegen/framedata.compressed"),
        },
    };
}
