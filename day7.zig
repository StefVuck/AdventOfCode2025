// Day 7: Laboratories - Tachyon Beam Splitting
// Note: Day 6 was completed in Python on a different computer.
// Simulate a tachyon beam starting at 'S' moving downward through a grid with splitters (^).
// When a beam hits a splitter, it stops and creates two new beams to the left and right.
// Count the total number of splits that occur. Use BFS to track all active beams and mark
// visited splitters to avoid counting them multiple times.

const std = @import("std");

const Beam = struct {
    row: i32,
    col: i32,
};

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

    var beams: [65536]Beam = undefined;
    var beam_count: usize = 1;
    beams[0] = Beam{ .row = 0, .col = start_col };

    var visited: [256][256]bool = undefined;
    for (0..256) |r| {
        for (0..256) |c| {
            visited[r][c] = false;
        }
    }

    var splits: u32 = 0;

    while (beam_count > 0) {
        var new_beams: [65536]Beam = undefined;
        var new_count: usize = 0;

        var i: usize = 0;
        while (i < beam_count) : (i += 1) {
            const beam = beams[i];
            const next_row = beam.row + 1;

            if (next_row >= rows) continue;

            const r = @as(usize, @intCast(next_row));
            const c = @as(usize, @intCast(beam.col));

            if (c >= grid[r].len) continue;

            if (grid[r][c] == '^') {
                if (visited[r][c]) continue;
                visited[r][c] = true;

                splits += 1;

                if (beam.col > 0) {
                    new_beams[new_count] = Beam{ .row = next_row, .col = beam.col - 1 };
                    new_count += 1;
                }

                if (beam.col + 1 < grid[r].len) {
                    new_beams[new_count] = Beam{ .row = next_row, .col = beam.col + 1 };
                    new_count += 1;
                }
            } else {
                new_beams[new_count] = Beam{ .row = next_row, .col = beam.col };
                new_count += 1;
            }
        }

        beam_count = new_count;
        @memcpy(beams[0..new_count], new_beams[0..new_count]);
    }

    std.debug.print("Total splits: {d}\n", .{splits});
}
