const build_config = @import("../build_config.zig");
const std = @import("std");
const terminal = @import("../terminal/main.zig");
const input = @import("../input.zig");
const renderer = @import("../renderer.zig");

pub const widgets = if (build_config.inspector) @import("widgets.zig") else struct {
    pub const key = struct {
        pub const Event = StubKeyEvent;
    };
    pub const renderer = struct {
        pub const Info = StubRendererInfo;
    };
    pub const surface = struct {
        pub const Mouse = StubMouse;
    };
};

pub const Inspector = if (build_config.inspector) @import("Inspector.zig") else StubInspector;
pub const KeyEvent = widgets.key.Event;

/// Stub types — these satisfy all downstream method/field accesses
/// when inspector is disabled, so no other files need patching.

const StubMouse = struct {
    last_xpos: f64 = 0,
    last_ypos: f64 = 0,
    last_point: ?terminal.Pin = null,
};

const StubRendererInfo = struct {
    pub const empty: @This() = .{};

    pub fn deinit(_: *@This(), _: std.mem.Allocator) void {}

    pub fn overlayFeatures(
        _: *const @This(),
        _: std.mem.Allocator,
    ) std.mem.Allocator.Error![]renderer.Overlay.Feature {
        return &.{};
    }
};

const StubKeyEvent = struct {
    event: input.KeyEvent = undefined,
    binding: []const input.Binding.Action = &.{},
    pty: []const u8 = "",

    pub fn deinit(_: *const @This(), _: std.mem.Allocator) void {}
};

const StubInspector = struct {
    mouse: StubMouse = .{},

    pub fn setup() void {}
    pub fn init(_: std.mem.Allocator) !@This() { return .{}; }
    pub fn deinit(_: *@This(), _: std.mem.Allocator) void {}
    pub fn render(_: *@This(), _: anytype) void {}

    pub fn rendererInfo(_: *@This()) *StubRendererInfo {
        return &stub_renderer_info;
    }

    pub fn recordKeyEvent(
        _: *@This(),
        _: std.mem.Allocator,
        _: StubKeyEvent,
    ) std.mem.Allocator.Error!void {}

    pub fn recordPtyRead(
        _: *@This(),
        _: std.mem.Allocator,
        _: *terminal.Terminal,
        _: []const u8,
    ) !void {}

    var stub_renderer_info: StubRendererInfo = .{};
};

test {
    if (build_config.inspector) {
        @import("std").testing.refAllDecls(@This());
    }
}
