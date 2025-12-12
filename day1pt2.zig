// Day 1 Part 2: Same dial tracking as part 1, but now we count every time the dial
// crosses 0 during the rotation, not just at the end. This requires iterating through
// each individual click rather than jumping directly to the final position.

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
            const clicks = distance;
            var i: u32 = 0;
            while (i < clicks) : (i += 1) {
                position = if (position == 0) 99 else position - 1;
                if (position == 0) zero_count += 1;
            }
        } else {
            const clicks = distance;
            var i: u32 = 0;
            while (i < clicks) : (i += 1) {
                position = if (position == 99) 0 else position + 1;
                if (position == 0) zero_count += 1;
            }
        }

        std.debug.print("After {s}: position = {d}\n", .{ line, position });
    }

    std.debug.print("\nPassword: {d}\n", .{zero_count});
}
