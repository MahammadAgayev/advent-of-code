const std = @import("std");

pub fn main(init: std.process.Init) !void {

    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    const io = init.io;

    if (args.len < 2) {
        return error.MissingArgument;
    }

    const input = try std.Io.Dir.cwd().readFileAlloc(io, args[1], allocator, .unlimited);
    const program = std.mem.trim(u8, input, " \r\n");

    const waypoint: []const u8 = "roygbv";

    std.debug.print("dist: {d}\n", .{ try dist(waypoint, program) });
    std.debug.print("dist2: {d}\n", .{ try dist2(waypoint, program) });
}

pub fn dist(waypoint: []const u8, program: []const u8) !usize {
    var total: usize = 0;
    var pos: usize = 0;

    for (program) |ch| {
        const next = std.mem.findScalar(u8, waypoint, ch) orelse return error.UnknownColor;

        // 2, then next is 3, pos is 2. => 6-2 +  6 - 3 = 12,
        // 3 + 6 - 2  - 1
        //
        const distance = waypoint.len - pos + next;
        total += (distance - 1) % waypoint.len + 1;
        pos = next;
    }

    return total;
}

pub fn dist2(waypoint: []const u8, program: []const u8) !usize {
    // find the lowest counter
    var lowest: usize = waypoint.len;
    for (program) |ch| {
        const idx = std.mem.findScalar(u8, waypoint, ch) orelse return error.UnknownColor;

        // this is because we want red as full len instead of zero
        if (idx != 0) {
            lowest = @min(lowest, idx);
        }
    }

    // well all reds, easy
    if (lowest == waypoint.len) {
        return waypoint.len * program.len;
    }

    // so experiments shows we are going to full laps anyways whatever the input is, the result changes on result of last distance
    return waypoint.len * (program.len - 1) + lowest;
}
