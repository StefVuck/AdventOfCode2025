// Day 7 Part 2: Quantum Tachyon Manifold - Many-Worlds Path Counting
// Count all possible timelines when a single quantum particle takes both left and right
// paths at each splitter. Use dynamic programming with memoization to count unique paths
// from the starting position to the bottom of the grid, where each splitter branches the
// timeline into multiple possible paths.

const std = @import("std");

var grid: [256][]const u8 = undefined;
var rows: usize = 0;
var memo: std.AutoHashMap(u64, u64) = undefined;

fn countPaths(row: i32, col: i32) u64 {
    if (row >= rows) return 1;

    const r = @as(usize, @intCast(row));
    const c = @as(usize, @intCast(col));

    if (c >= grid[r].len) return 1;

    const key = (@as(u64, @intCast(row)) << 32) | @as(u64, @intCast(col));
    if (memo.get(key)) |cached| {
        return cached;
    }

    var total: u64 = 0;

    if (grid[r][c] == '^') {
        if (col > 0) {
            total += countPaths(row + 1, col - 1);
        }
        if (col + 1 < grid[r].len) {
            total += countPaths(row + 1, col + 1);
        }
    } else {
        total = countPaths(row + 1, col);
    }

    memo.put(key, total) catch unreachable;
    return total;
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        std.debug.print("Usage: {s} <input_file>\n", .{args[0]});
        return;
    }

    const file = try std.fs.cwd().openFile(args[1], .{});
    defer file.close();

    const content = try file.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(content);

    var start_col: i32 = 0;

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        for (trimmed, 0..) |c, i| {
            if (c == 'S') {
                start_col = @intCast(i);
            }
        }

        grid[rows] = trimmed;
        rows += 1;
    }

    memo = std.AutoHashMap(u64, u64).init(allocator);
    defer memo.deinit();

    const result = countPaths(0, start_col);
    std.debug.print("Total timelines: {d}\n", .{result});
}
