const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        return error.MissingArgument;
    }

    const data = try std.Io.Dir.cwd().readFileAlloc(io, args[1], arena, .unlimited);
    var it = std.mem.tokenizeScalar(u8, data, '\n');

    var total: usize = 0;
    while (it.next()) |line| {
        const s = solve(line);
        //std.debug.print("{s} -> {d}\n", .{ line, s });
        total += s;
    }

    std.debug.print("part 1 total: {d}\n", .{total});
    // part 2 , maninpute data, remove \n
    var i: usize = 0;
    for (data) |c| {
        if (c != '\n') {
            data[i] = c;
            i+=1;
        }
    }

    const total2 = solve(data[0..i]);
    std.debug.print("part 2 total: {d}\n", .{total2});
}

pub fn solve(str: []const u8) usize {
    var sequence: usize = 1;

    while (sequence <= str.len) : (sequence += 1) {
        if (comparePosition(str, sequence)) {
            return sequence;
        }
    }

    return 0;
}

// for sample sequence compare elements from all possible sequencens from the string.
pub fn comparePosition(str: []const u8, sequence: usize) bool {
    for (0..sequence) |pos| {
        var seen: ?u8 = null;
        var i = pos;

        while (i < str.len) : (i += sequence) {
            const c = str[i];
            if (c == '?') {
                continue;
            }

            if (seen) |s| {
                if (s != c) {
                    return false;
                }
            } else {
                seen = c;
            }
        }
    }

    return true;
}


// rgbrgbrgbr
// ?rv
// o??v???y
// ??bg?v??
// ??b?????
// ???

// we need to find shortest repeating sequence, even cutoff

// such as take r, next one should be r, its not, sequence is
// rg, next one should be r,
// sequence is rgb, next one should be r, next one should be g, next one should be b.
// the problem is validate the given sequence, this is brute force no?
// oke gotta be smart about it
//
// given rgbrgb
// take r, compare with index+1, overflows always match,
//
// take rg match with br, no match
// take rbg, match with rgb,
//
// rgbrgbrgb,
//
// rgb matched with next, then take next match rgb, like iterator for the sequence, nice, if matches done.
// ?rv ->
//
// remember there's fixed amount of options,
//
//
// give r, rrv, three instructions, minimally...... hmmmmmmmm,
// let's work on special case for single variable of ? it doesn't matter
// ??bg?v??
// what is to do here? the ? should be easy, always match, rightttt? riighttT?
//
//
// input like ???rgb is trouble,
//
// th intuitive solution is since we kinda know how to solve a valid one, we can, force all other solutions
//
// then for each position there's 6 different option, limited so i can brute force, welll we allm know we can be smarter than this,
//
//
// so how? what do you expect to do ? fuck i'm tired, given
//
// ??bg?v?? -> i know i have bg and v,
//
//
// oke we have valid function, where we pas the sequence and it checks if its valid, ? is wildcard
//
//
// ? == ? => true
// ? == b => true
//
// isValid(pos =1)
// ? b!= g
// ?? == bg => true
// bg == ?v =? false
//
// sequence = 1
//
// iter + sequence,
//
//
//
