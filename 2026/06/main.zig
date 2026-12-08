const std = @import("std");

const Graph = std.AutoArrayHashMapUnmanaged(u32, Node);

const Node = struct {
    degree: u32 = 0,
    removed: bool = false,
    edges: std.ArrayList(u32) = .empty,
};

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();

    const args = try init.minimal.args.toSlice(gpa);

    if (args.len < 2) {
        return error.MissingArgument;
    }

    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], gpa, .unlimited);
    var it = std.mem.tokenizeScalar(u8, data, '\n');
    var graph: Graph = .empty;

    while (it.next()) |line| {

       const part0, const part1 = std.mem.cutScalar(u8, line, '-') orelse {
           return error.BadInput;
       };

       const node0 = try std.fmt.parseInt(u32, part0, 10);

       var nodeIt = std.mem.tokenizeScalar(u8, part1, ',');

       while (nodeIt.next()) |s| {
           const nodeN = try std.fmt.parseInt(u32, s, 10);

           try addEdge(gpa, &graph, node0, nodeN);
           try addEdge(gpa, &graph, nodeN, node0);
       }
    }

    const middle = try findGraphCenter(gpa, &graph);

    std.debug.print("{d}", .{middle});
}

pub fn addEdge(gpa: std.mem.Allocator, graph: *Graph, a: u32, b: u32) !void {

    const node = try graph.getOrPut(gpa, a);

    if (!node.found_existing) {
        node.value_ptr.* = .{};
    }

    if (std.mem.indexOfScalar(u32, node.value_ptr.edges.items, b) != null) {
        return;
    }

    try node.value_ptr.edges.append(gpa, b);
    node.value_ptr.degree += 1;
}

pub fn findGraphCenter(gpa: std.mem.Allocator, graph: *Graph) !u32 {

    var it = graph.iterator();

    // so we fetch all the borders first
    var start: std.ArrayList(u32) = .empty;
    var next: std.ArrayList(u32) = .empty;
    while (it.next()) |node| {
        if (node.value_ptr.degree < 4)  {
            try start.append(gpa, node.key_ptr.*);
        }
    }

    var nodes = graph.count();
    while (nodes > start.items.len) {
        for (start.items) |k| {
            graph.getPtr(k).?.removed = true;
        }

        for (start.items) |k| {
            const edges = graph.getPtr(k).?.edges;

            for (edges.items) |edge| {
                const edgeNode = graph.getPtr(edge).?;

                if (edgeNode.removed) continue;

                if (edgeNode.degree == 4) {
                    try next.append(gpa, edge);
                }
                edgeNode.degree-=1;
            }
        }

        nodes -= start.items.len;
        std.mem.swap(std.ArrayList(u32), &start, &next);
        next.clearRetainingCapacity();
    }

    if (start.items.len != 1) return error.NoMiddle;

    return start.items[0];
}
