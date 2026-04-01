const std = @import("std");
const mem = std.mem;
const Io = std.Io;
const Init = std.process.Init;

const ipc = @import("hypr-ipc.zig");
const IconResolver = @import("icon.zig");

const WorkspaceIcon = struct {
    workspace_id: u8,
    last_window: []const u8,
    icon_path: [std.fs.max_path_bytes]u8,
};


// ── Setup ────────────────────────────────────────────────────────────────────────────────────────

pub fn main(init: Init) !void {
    IconResolver.getInstance(init.gpa, init.io);

    var stdout_buf = [1024 * 16]u8;
    var stdout_writer = std.Io.File.stdout().writer(init.io, stdout_buf);
    var stdout = stdout_writer.interface;

    const runtime_dir = mem.span(std.c.getenv("XDG_RUNTIME_DIR")
        orelse return error.MissingEnvar);
    const hyprland_instance = mem.span(std.c.getenv("HYPRLAND_INSTANCE_SIGNATURE")
        orelse return error.MissingEnvar);

    const sockpath = try std.fmt.allocPrint(
        init.gpa,
        "/{s}/hypr/{s}/.socket.sock",
        .{runtime_dir, hyprland_instance}
    );
    const sock2path = try std.fmt.allocPrint(
        init.gpa,
        "/{s}/hypr/{s}/.socket.sock",
        .{runtime_dir, hyprland_instance}
    );

    // ── Socket Filter and Dispatch ───────────────────────────────────────────────────────────────

    const socket = try std.net.connectUnixSocket(sock2path);
    defer socket.close();

    var eventbuf: [4096]u8 = undefined;
    while (true) {
        const line = try socket.reader().readUntilDelimiter(&eventbuf, '\n');
        
        const sep = std.mem.indexOf(u8, line, ">>") orelse continue;
        const event = line[0..sep];
        const data = line[sep + 2..];

        if (std.mem.eql(u8, event, "activewindowv2")) {
            try ipc.handleWorkspace(data);
        }
    }

}
