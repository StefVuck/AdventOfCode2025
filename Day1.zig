// Day 1: Track a dial position starting at 50, moving L or R with wrapping at 0/99.
// Count how many times the dial points to 0 after each rotation. Using u8 for position
// since we don't need negatives or values over 100. The logic moves the pointer, checks
// if it's at 0, and maintains a running total.

const std = @import("std");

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

    // File handle magic
    const file = try std.fs.cwd().openFile(args[1], .{});
    defer file.close();

    const content = try file.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(content);

    var position: u8 = 50;
    var zero_count: u32 = 0;

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |line| {
        if (line.len < 2) continue;

        const direction = line[0];
        const distance = try std.fmt.parseInt(u32, line[1..], 10);

        if (direction == 'L') {
            const dist_mod = distance % 100;
            position = @intCast((position + 100 - dist_mod) % 100);
        } else {
            position = @intCast((position + (distance % 100)) % 100);
        }

        if (position == 0) zero_count += 1;

        std.debug.print("After {s}: position = {d}\n", .{ line, position });
    }

    std.debug.print("\nPassword: {d}\n", .{zero_count});
}
