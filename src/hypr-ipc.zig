const std = @import("std");
const mem = std.mem;

const Workspace = struct {
    id: u8,
    name: []const u8,
    monitor: []const u8,
    monitorID: u8,
    windows: u8,
    hasfullscreen: bool,
    lastwindow: []const u8, // Will be a client's address
    lastwindowtitle: []const u8,
    ispersistent: bool,
    tiledLayout: []const u8,
};

const Client = struct {
    address: []const u8,
    mapped: bool,
    hidden: bool,
    at: [2]i32,
    size: [2]u32,
    workspace: struct {
        id: u32,
        name: []const u8,
    },
    floating: bool,
    monitor: u32,
    class: []const u8,
    title: []const u8,
    initialClass: []const u8,
    initialTitle: []const u8,
    pid: u32,
    xwayland: bool,
    pinned: bool,
    fullscreen: u32,
    fullscreenClient: u32,
    overFullscreen: bool,
    swallowing: []const u8,
    focusHistoryID: u32,
    inhibitingIdle: bool,
    xdgTag: []const u8,
    xdgDescription: []const u8,
    contentType: []const u8,
    stableId: []const u8,
};

pub fn hyprRequest(
    allocator: std.mem.Allocator,
    sockpath: []const u8,
    command: []const u8
) error{MissingEnvar}![]const u8 {
    const socket = try std.net.connectUnixSocket(sockpath);
    defer socket.close();

    try socket.writer().writeAll(command);

    return try socket.reader().readAllAlloc(allocator, 1024 * 1024);
}
