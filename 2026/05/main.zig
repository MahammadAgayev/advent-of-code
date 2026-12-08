const std = @import("std");

const Button = union(enum) {
    append: []const u8,
    mul: u128,
    div: u128,
    replace: struct { from: []const u8, to: []const u8 },
    oct,
    bksp,
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        return error.MissingArgument;
    }

    const data = try std.Io.Dir.cwd().readFileAlloc(io, args[1], arena, .unlimited);

    var buttons: std.ArrayList(Button) = .empty;
    var it = std.mem.tokenizeAny(u8, data, "[] \r\n");
    while (it.next()) |tok| {
        try buttons.append(arena, try parseButton(tok));
    }

    std.debug.print("part 1: {d}\n", .{try solve(arena, buttons.items, 3, null)});
    std.debug.print("part 2: {d}\n", .{try solve(arena, buttons.items, std.math.maxInt(usize), 9999)});
}

fn parseButton(tok: []const u8) !Button {
    if (std.mem.eql(u8, tok, "oct")) return .oct;
    if (std.mem.eql(u8, tok, "bksp")) return .bksp;
    if (tok[0] == '*') return .{ .mul = try std.fmt.parseInt(u128, tok[1..], 10) };
    if (tok[0] == '/') return .{ .div = try std.fmt.parseInt(u128, tok[1..], 10) };
    if (std.mem.indexOf(u8, tok, "->")) |i| {
        return .{ .replace = .{ .from = tok[0..i], .to = tok[i + 2 ..] } };
    }
    return .{ .append = tok };
}

pub fn solve(arena: std.mem.Allocator, buttons: []const Button, presses: usize, limit: ?u128) !u128 {
    var seen: std.AutoHashMapUnmanaged(u128, void) = .empty;
    try seen.put(arena, 0, {});

    var frontier: std.ArrayList(u128) = .empty;
    try frontier.append(arena, 0);

    for (0..presses) |_| {
        if (frontier.items.len == 0) break;

        var next: std.ArrayList(u128) = .empty;
        for (frontier.items) |v| {
            for (buttons) |b| {
                const r = press(arena, v, b) catch |err| {
                    if (err == error.Overflow and limit != null) continue;
                    return err;
                };
                if (limit) |l| {
                    if (r > l) continue;
                }
                if (!seen.contains(r)) {
                    try seen.put(arena, r, {});
                    try next.append(arena, r);
                }
            }
        }
        frontier = next;
    }

    var sum: u128 = 0;
    var keys = seen.keyIterator();
    while (keys.next()) |k| {
        sum += k.*;
    }
    return sum;
}

fn press(arena: std.mem.Allocator, v: u128, b: Button) !u128 {
    var buf: [64]u8 = undefined;
    const digits = try std.fmt.bufPrint(&buf, "{d}", .{v});

    switch (b) {
        .append => |a| {
            if (v == 0) return std.fmt.parseInt(u128, a, 10);
            const s = try std.mem.concat(arena, u8, &.{ digits, a });
            return std.fmt.parseInt(u128, s, 10);
        },
        .mul => |a| {
            const r = @mulWithOverflow(v, a);
            if (r[1] != 0) return error.Overflow;
            return r[0];
        },
        .div => |a| return v / a,
        .replace => |r| {
            const s = try std.mem.replaceOwned(u8, arena, digits, r.from, r.to);
            return std.fmt.parseInt(u128, s, 10);
        },
        .oct => {
            const s = try std.fmt.bufPrint(&buf, "{o}", .{v});
            return std.fmt.parseInt(u128, s, 10);
        },
        .bksp => return v / 10,
    }
}
