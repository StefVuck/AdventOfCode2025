// Day 2: Find invalid product IDs that are repeated patterns (e.g., 1234 repeated
// twice becomes 12341234). Check if a number's string representation can be split
// in half with both halves being identical. Sum all invalid IDs in the given ranges.

const std = @import("std");

fn isInvalid(id: u64) bool {
    var buf: [32]u8 = undefined;
    const str = std.fmt.bufPrint(&buf, "{d}", .{id}) catch return false;

    if (str.len % 2 != 0) return false;

    const half = str.len / 2;
    const first_half = str[0..half];
    const second_half = str[half..];

    return std.mem.eql(u8, first_half, second_half);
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
