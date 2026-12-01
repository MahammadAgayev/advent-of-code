const std = @import("std");

pub fn main(minimal: std.process.Init.Minimal) !void {
    var arena_state = std.heap.ArenaAllocator.init(std.heap.page_allocator);

    defer arena_state.deinit();

    const arena = arena_state.allocator();

    var threaded: std.Io.Threaded = .init(arena, .{});
    defer threaded.deinit();
    const io = threaded.io();

    const args = try minimal.args.toSlice(arena);
    if (args.len < 2) {
        return error.MissingArgument;
    }

    const data = try std.Io.Dir.cwd().readFileAlloc(io, args[1], arena, .unlimited);

    var lines = std.mem.tokenizeScalar(u8, data, '\n');

    while (lines.next()) |line| {
        std.debug.print("line: {s}\n", .{line});
    }
}
