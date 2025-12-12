// Day 5 Part 2: Calculate the total count of all unique IDs covered by the fresh
// ranges. Merge overlapping ranges to avoid double-counting and sum their sizes.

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

    var fresh_count: u64 = 0;

    if (range_count == 0) {
        std.debug.print("Fresh ingredients: 0\n", .{});
        return;
    }

    var sorted_ranges: [1024]Range = undefined;
    @memcpy(sorted_ranges[0..range_count], ranges[0..range_count]);

    var i: usize = 0;
    while (i < range_count - 1) : (i += 1) {
        var j: usize = i + 1;
        while (j < range_count) : (j += 1) {
            if (sorted_ranges[i].start > sorted_ranges[j].start) {
                const temp = sorted_ranges[i];
                sorted_ranges[i] = sorted_ranges[j];
                sorted_ranges[j] = temp;
            }
        }
    }

    var merged: [1024]Range = undefined;
    var merged_count: usize = 0;
    merged[0] = sorted_ranges[0];
    merged_count = 1;

    i = 1;
    while (i < range_count) : (i += 1) {
        const current = sorted_ranges[i];
        var last = &merged[merged_count - 1];

        if (current.start <= last.end + 1) {
            if (current.end > last.end) {
                last.end = current.end;
            }
        } else {
            merged[merged_count] = current;
            merged_count += 1;
        }
    }

    i = 0;
    while (i < merged_count) : (i += 1) {
        fresh_count += merged[i].end - merged[i].start + 1;
    }

    std.debug.print("Fresh ingredients: {d}\n", .{fresh_count});
}
