// Day 11 Part 2: Path Counting with Required Nodes
// Count paths from 'svr' to 'out' that visit both 'dac' and 'fft'. Use DP with state
// tracking which required nodes have been visited via 2-bit flags. State is (current_node,
// visited_dac, visited_fft) and count_paths(node, flags) sums count_paths(child, flags | new_flags).
// Only count paths that reach 'out' with both flags set.

const std = @import("std");

const Allocator = std.mem.Allocator;

const DAC_FLAG: u2 = 1;
const FFT_FLAG: u2 = 2;
const BOTH_FLAGS: u2 = 3;

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.fs.File.stdout();

    var args = std.process.args();
    _ = args.next();
    const filename = args.next() orelse {
        var out_buf: [64]u8 = undefined;
        var stderr_writer = std.fs.File.stderr().writer(&out_buf);
        try stderr_writer.interface.print("Usage: day11p2 <input.txt>\n", .{});
        try stderr_writer.interface.flush();
        return;
    };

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

    // Memoisation cache: map (node_string, flags) -> count
    // We use 4 separate StringHashMaps, one for each flag state
    var memo: [4]std.StringHashMap(u64) = undefined;
    for (0..4) |i| {
        memo[i] = std.StringHashMap(u64).init(allocator);
    }
    defer {
        for (0..4) |i| {
            memo[i].deinit();
        }
    }

    const result = try countPaths("svr", 0, &graph, &memo, allocator);

    var out_buf: [64]u8 = undefined;
    var stdout_writer = stdout.writer(&out_buf);
    try stdout_writer.interface.print("{}\n", .{result});
    try stdout_writer.interface.flush();
}

fn countPaths(
    node: []const u8,
    flags_in: u2,
    graph: *std.StringHashMap(std.ArrayListUnmanaged([]const u8)),
    memo: *[4]std.StringHashMap(u64),
    allocator: Allocator,
) !u64 {
    // Update flags based on current node
    var flags = flags_in;
    if (std.mem.eql(u8, node, "dac")) {
        flags |= DAC_FLAG;
    } else if (std.mem.eql(u8, node, "fft")) {
        flags |= FFT_FLAG;
    }

    // Base case
    if (std.mem.eql(u8, node, "out")) {
        return if (flags == BOTH_FLAGS) 1 else 0;
    }

    // Check memo
    if (memo[flags].get(node)) |cached| {
        return cached;
    }

    // Recursive case
    var total: u64 = 0;
    if (graph.get(node)) |children| {
        for (children.items) |child| {
            total += try countPaths(child, flags, graph, memo, allocator);
        }
    }

    // Store in memo
    try memo[flags].put(node, total);

    return total;
}
