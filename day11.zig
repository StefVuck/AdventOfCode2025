// Day 11: Reactor - Path Counting in DAG
// Count all distinct paths from 'you' to 'out' in a directed graph. Use dynamic programming
// with memoization where count_paths(node) = sum of count_paths(child) for all children,
// base case count_paths('out') = 1. Memoization avoids recomputing paths for nodes visited
// multiple times. Works because the graph is a DAG with no cycles.

const std = @import("std");

const Allocator = std.mem.Allocator;

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.fs.File.stdout();

    // Get filename from command line args
    var args = std.process.args();
    _ = args.next(); // skip program name
    const filename = args.next() orelse {
        var out_buf: [64]u8 = undefined;
        var stderr_writer = std.fs.File.stderr().writer(&out_buf);
        try stderr_writer.interface.print("Usage: day11 <input.txt>\n", .{});
        try stderr_writer.interface.flush();
        return;
    };

    // Read file
    const file = try std.fs.cwd().openFile(filename, .{});
    defer file.close();
    const input = try file.readToEndAlloc(allocator, 10 * 1024 * 1024);
    defer allocator.free(input);

    // Map from node name to list of children
    var graph = std.StringHashMap(std.ArrayListUnmanaged([]const u8)).init(allocator);
    defer {
        var it = graph.valueIterator();
        while (it.next()) |list| {
            list.deinit(allocator);
        }
        graph.deinit();
    }

    // Parse input
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        // Find ": " separator
        const colon_pos = std.mem.indexOf(u8, trimmed, ": ") orelse continue;
        const src = trimmed[0..colon_pos];
        const dests_str = trimmed[colon_pos + 2 ..];

        var children = std.ArrayListUnmanaged([]const u8){};
        var dests = std.mem.splitScalar(u8, dests_str, ' ');
        while (dests.next()) |dest| {
            if (dest.len > 0) {
                try children.append(allocator, dest);
            }
        }

        try graph.put(src, children);
    }

    // Memoisation cache
    var memo = std.StringHashMap(u64).init(allocator);
    defer memo.deinit();

    const result = try countPaths("you", &graph, &memo, allocator);

    var out_buf: [64]u8 = undefined;
    var stdout_writer = stdout.writer(&out_buf);
    try stdout_writer.interface.print("{}\n", .{result});
    try stdout_writer.interface.flush();
}

fn countPaths(
    node: []const u8,
    graph: *std.StringHashMap(std.ArrayListUnmanaged([]const u8)),
    memo: *std.StringHashMap(u64),
    allocator: Allocator,
) !u64 {
    // Base case
    if (std.mem.eql(u8, node, "out")) {
        return 1;
    }

    // Check memo
    if (memo.get(node)) |cached| {
        return cached;
    }

    // Recursive case
    var total: u64 = 0;
    if (graph.get(node)) |children| {
        for (children.items) |child| {
            total += try countPaths(child, graph, memo, allocator);
        }
    }

    // Store in memo
    try memo.put(node, total);

    return total;
}
