const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        return error.MissingArgument;
    }

    var rows: std.ArrayList([]const u8) = .empty;

    const data = try std.Io.Dir.cwd().readFileAlloc(io, args[1], arena, .unlimited);
    var it = std.mem.tokenizeScalar(u8, data, '\n');

    while (it.next()) |line| {
        try rows.append(arena, line);
    }

    const grid = rows.items;
    const c = squares(grid);
    const r = rotatedSquares(grid);

    std.debug.print("{d}\n{d}\n", .{ c, r });
}

pub fn squares(grid: [][]const u8) i32 {
    var count: i32 = 0;

    for (grid, 0..) |row, i| {
        for (row, 0..) |cell, j1| {
            if (cell != '#') {
                continue;
            }

            var j2 = j1 + 1;
            while (j2 < row.len) : (j2 += 1) {
                if (row[j2] != '#') {
                    continue;
                }

                if (squareFromPair(i, j1, j2, grid)) {
                    count += 1;
                }
            }
        }
    }

    return count;
}

pub fn squareFromPair(rowId: usize, j1: usize, j2: usize, grid: [][]const u8) bool {
    // for pair to form a square the another pair should be at same distance
    // between j1 and j2
    //
    const dist = j2 - j1;

    // then the both from j2 and j1 up from them there should be a tree

    const nextRowId = rowId + dist;

    if (nextRowId >= grid.len) {
        return false;
    }

    const nextRow = grid[nextRowId];

    if (nextRow[j1] == '#' and nextRow[j2] == '#') {
        return true;
    }

    return false;
}

fn isTree(grid: [][]const u8, x: isize, y: isize) bool {
    if (y < 0 or y >= grid.len) {
        return false;
    }

    const row = grid[@intCast(y)];

    if (x < 0 or x >= row.len) {
        return false;
    }

    return row[@intCast(x)] == '#';
}

pub fn rotatedSquares(grid: [][]const u8) i32 {
    var count: i32 = 0;

    var width: usize = 0;
    for (grid) |row| {
        width = @max(width, row.len);
    }

    const h: isize = @intCast(grid.len);
    const w: isize = @intCast(width);

    for (grid, 0..) |row, i| {
        for (row, 0..) |cell, j| {
            if (cell != '#') {
                continue;
            }

            const x: isize = @intCast(j);
            const y: isize = @intCast(i);

            // Edge vectors with dx > 0 and dy >= 0 give each square exactly one start corner.
            var dx: isize = 1;
            while (dx < w) : (dx += 1) {
                var dy: isize = 0;
                while (dy < h) : (dy += 1) {
                    if (isTree(grid, x + dx, y + dy) and
                        isTree(grid, x + dx - dy, y + dy + dx) and
                        isTree(grid, x - dy, y + dx))
                    {
                        count += 1;
                    }
                }
            }
        }
    }

    return count;
}
