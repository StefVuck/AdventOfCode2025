// Day 5: Check which ingredient IDs fall within the fresh ranges. Parse the range
// specifications and query each ingredient ID to see if it's contained in any range.
// Count how many of the available IDs are fresh.

const std = @import("std");

const Range = struct {
    start: u64,
    end: u64,
};

fn isFresh(id: u64, ranges: []const Range) bool {
    for (ranges) |range| {
        if (id >= range.start and id <= range.end) {
            return true;
        }
    }
    return false;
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

    var ranges: [1024]Range = undefined;
    var range_count: usize = 0;

    var ids: [1024]u64 = undefined;
    var id_count: usize = 0;

    var in_ranges = true;
    var lines = std.mem.splitScalar(u8, content, '\n');

    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) {
            in_ranges = false;
            continue;
        }

        if (in_ranges) {
            var parts = std.mem.splitScalar(u8, trimmed, '-');
            const start = try std.fmt.parseInt(u64, parts.next().?, 10);
            const end = try std.fmt.parseInt(u64, parts.next().?, 10);
            ranges[range_count] = Range{ .start = start, .end = end };
            range_count += 1;
        } else {
            ids[id_count] = try std.fmt.parseInt(u64, trimmed, 10);
            id_count += 1;
        }
    }

    var fresh_count: u32 = 0;

    var i: usize = 0;
    while (i < id_count) : (i += 1) {
        if (isFresh(ids[i], ranges[0..range_count])) {
            fresh_count += 1;
        }
    }

    std.debug.print("Fresh ingredients: {d}\n", .{fresh_count});
}
