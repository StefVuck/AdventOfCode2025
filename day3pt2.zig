// Day 3 Part 2: Now select twelve batteries from each bank instead of two. Find the
// twelve largest digits while preserving their original order to form the maximum
// 12-digit number. Sum the results across all banks.

const std = @import("std");

fn maxJoltage(bank: []const u8) u64 {
    const n = bank.len;
    const to_keep = 12;
    const to_skip = n - to_keep;

    var result: u64 = 0;
    var skip_remaining = to_skip;
    var i: usize = 0;

    while (i < n and (n - i) > skip_remaining) {
        var max_digit: u8 = 0;
        var max_pos: usize = i;

        const window_end = i + skip_remaining + 1;
        var j: usize = i;
        while (j < window_end and j < n) : (j += 1) {
            const digit = bank[j] - '0';
            if (digit > max_digit) {
                max_digit = digit;
                max_pos = j;
            }
        }

        result = result * 10 + max_digit;
        skip_remaining -= (max_pos - i);
        i = max_pos + 1;
    }

    return result;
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

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        const max = maxJoltage(trimmed);
        total += max;
        std.debug.print("{s}: {d}\n", .{ trimmed, max });
    }

    std.debug.print("\nTotal: {d}\n", .{total});
}
