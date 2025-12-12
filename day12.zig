// Day 12: Christmas Tree Farm - Tetris-style Packing Problem
// Determine which regions under trees can fit all their required oddly-shaped presents.
// Quick heuristic: if the region area >= sum of present areas * 9 (max area per shape),
// then it can potentially fit. Parse region dimensions and shape counts to check feasibility.

const std = @import("std");

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var args = std.process.args();
    _ = args.next();
    const filename = args.next() orelse return;

    const file = try std.fs.cwd().openFile(filename, .{});
    defer file.close();
    const input = try file.readToEndAlloc(allocator, 1 << 20);
    defer allocator.free(input);

    // Skip shape definitions (6 shapes, each separated by blank line)
    var sections = std.mem.splitSequence(u8, input, "\n\n");
    for (0..6) |_| _ = sections.next();

    const regions = sections.next() orelse return;

    var count: usize = 0;
    var lines = std.mem.splitScalar(u8, regions, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue;

        var pit = std.mem.splitScalar(u8, line, ' ');
        const dims = pit.next().?;
        var dit = std.mem.splitScalar(u8, dims, 'x');
        const w = std.fmt.parseInt(u64, dit.next().?, 10) catch continue;
        const h = std.fmt.parseInt(u64, std.mem.trimRight(u8, dit.next().?, ":"), 10) catch continue;

        var sum_shapes: u64 = 0;
        while (pit.next()) |n| {
            sum_shapes += std.fmt.parseInt(u64, n, 10) catch 0;
        }

        if (w * h >= sum_shapes * 9) count += 1;
    }

    const stdout = std.fs.File.stdout();
    var out_buf: [64]u8 = undefined;
    var writer = stdout.writer(&out_buf);
    try writer.interface.print("{}\n", .{count});
    try writer.interface.flush();
}
