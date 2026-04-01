const std = @import("std");
const mem = std.mem;

// ── Icon Type ────────────────────────────────────────────────────────────────────────────────────

const Icon = struct {
    path: [std.fs.max_path_bytes]u8,
};


// ── Builder ──────────────────────────────────────────────────────────────────────────────────────

const IconResolver = @This();

var instance: ?IconResolver = null;

cache: std.StringHashMap([]const u8),
allocator: mem.Allocator,
io: std.Io,

pub fn getInstance(allocator: mem.Allocator, io: std.Io) !*IconResolver {
    if (instance == null) {
        instance = IconResolver{
            .cache = std.StringHashMap([]const u8).init(allocator),
            .allocator = allocator,
            .io = io
        };
    }
    return &instance.?;
}

pub fn lookup(self: *IconResolver, app_name: []const u8) !?[]const u8 {
    if (self.cache.get(app_name)) |cached| {
        return cached;
    }

    const path = try self.resolveXdgIcon(app_name) orelse return null;
    try self.cache.put(try self.allocator.dupe(u8, app_name), path);
    return path;
}

fn resolveXdgIcon(allocator: mem.Allocator, io: std.Io, app_name: []const u8) ?[]const u8 {
    _ = allocator;
    _ = io;
    _ = app_name;
}
