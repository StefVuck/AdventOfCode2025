// Day 2 Part 2: Extended pattern matching where a number is invalid if it's any
// sequence repeated at least twice (not just exactly twice). Check all divisors
// of the string length to find repeating patterns like 123123, 1212, or 111.

const std = @import("std");

fn isInvalid(id: u64) bool {
    var buf: [32]u8 = undefined;
    const str = std.fmt.bufPrint(&buf, "{d}", .{id}) catch return false;

    var pattern_len: usize = 1;
    while (pattern_len <= str.len / 2) : (pattern_len += 1) {
        if (str.len % pattern_len != 0) continue;

        const pattern = str[0..pattern_len];
        var valid = true;
        var i: usize = pattern_len;
        while (i < str.len) : (i += pattern_len) {
            if (!std.mem.eql(u8, pattern, str[i .. i + pattern_len])) {
                valid = false;
                break;
            }
        }

        if (valid) return true;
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

    var total: u64 = 0;

    var ranges = std.mem.splitScalar(u8, content, ',');
    while (ranges.next()) |range| {
        const trimmed = std.mem.trim(u8, range, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        var parts = std.mem.splitScalar(u8, trimmed, '-');
        const start_str = parts.next() orelse continue;
        const end_str = parts.next() orelse continue;

        const start = try std.fmt.parseInt(u64, start_str, 10);
        const end = try std.fmt.parseInt(u64, end_str, 10);

        var id = start;
        while (id <= end) : (id += 1) {
            if (isInvalid(id)) {
                total += id;
            }
        }
    }

    std.debug.print("Total: {d}\n", .{total});
}
