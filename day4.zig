// Day 4: Count paper rolls that can be accessed by forklifts. A roll is accessible
// if it has fewer than 4 adjacent rolls in the 8 surrounding positions. Parse the
// grid and check each @ symbol's neighbor count.

const std = @import("std");

fn countNeighbors(grid: []const []const u8, row: usize, col: usize) u32 {
    var count: u32 = 0;

    const dirs = [_][2]i32{
        .{ -1, -1 }, .{ -1, 0 }, .{ -1, 1 },
        .{ 0, -1 },  .{ 0, 1 },  .{ 1, -1 },
        .{ 1, 0 },   .{ 1, 1 },
    };

    for (dirs) |dir| {
        const nr = @as(i32, @intCast(row)) + dir[0];
        const nc = @as(i32, @intCast(col)) + dir[1];

        if (nr >= 0 and nr < grid.len and nc >= 0 and nc < grid[0].len) {
            const r = @as(usize, @intCast(nr));
            const c = @as(usize, @intCast(nc));
            if (grid[r][c] == '@') count += 1;
        }
    }

    return count;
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

    var grid: [256][]const u8 = undefined;
    var rows: usize = 0;

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;
        grid[rows] = trimmed;
        rows += 1;
    }

    var accessible: u32 = 0;

    var r: usize = 0;
    while (r < rows) : (r += 1) {
        var c: usize = 0;
        while (c < grid[r].len) : (c += 1) {
            if (grid[r][c] == '@') {
                const neighbors = countNeighbors(grid[0..rows], r, c);
                if (neighbors < 4) {
                    accessible += 1;
                }
            }
        }
    }

    std.debug.print("Accessible rolls: {d}\n", .{accessible});
}
