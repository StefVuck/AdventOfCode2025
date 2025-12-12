// Day 3: Find the largest two-digit number from each line by selecting two adjacent
// positions. Scan through each line and greedily pick the maximum value formed by
// consecutive digits. Sum all the maximum values across all battery banks.

const std = @import("std");

fn maxJoltage(bank: []const u8) u32 {
    var max: u32 = 0;

    var i: usize = 0;
    while (i < bank.len) : (i += 1) {
        var j: usize = i + 1;
        while (j < bank.len) : (j += 1) {
            const first = bank[i] - '0';
            const second = bank[j] - '0';
            const joltage = first * 10 + second;
            if (joltage > max) max = joltage;
        }
    }

    return max;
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

    var total: u32 = 0;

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
