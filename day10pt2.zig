// Day 10 Part 2: Joltage Counter Configuration
// Configure joltage counters to target values by pressing buttons that increment counters.
// Build augmented matrix [A | b] where A[i][j] = 1 if button j affects counter i, then
// perform Gaussian elimination with partial pivoting to RREF. Set free variables to 0 to
// minimize total presses, back-substitute to find pivot values, round to integers and sum.
// For the leaderboard I just used a Python linear programming solver.

const std = @import("std");

const Allocator = std.mem.Allocator;

fn parseLine(allocator: Allocator, line: []const u8, buttons: *std.ArrayListUnmanaged([]usize), target_vals: *std.ArrayListUnmanaged(i64)) !void {
    target_vals.clearRetainingCapacity();

    var i: usize = 0;

    // Skip past indicator lights
    while (i < line.len and line[i] != ']') : (i += 1) {}
    i += 1;

    // Parse buttons (x,y,z)
    while (i < line.len) {
        if (line[i] == '(') {
            i += 1;
            var btn_list = std.ArrayListUnmanaged(usize){};
            while (i < line.len and line[i] != ')') {
                if (line[i] >= '0' and line[i] <= '9') {
                    var num: usize = 0;
                    while (i < line.len and line[i] >= '0' and line[i] <= '9') {
                        num = num * 10 + (line[i] - '0');
                        i += 1;
                    }
                    try btn_list.append(allocator, num);
                } else {
                    i += 1;
                }
            }
            try buttons.append(allocator, try btn_list.toOwnedSlice(allocator));
        } else if (line[i] == '{') {
            i += 1;
            while (i < line.len and line[i] != '}') {
                if (line[i] >= '0' and line[i] <= '9') {
                    var num: i64 = 0;
                    while (i < line.len and line[i] >= '0' and line[i] <= '9') {
                        num = num * 10 + (line[i] - '0');
                        i += 1;
                    }
                    try target_vals.append(allocator, num);
                } else {
                    i += 1;
                }
            }
            break;
        } else {
            i += 1;
        }
    }
}

fn solve(allocator: Allocator, buttons: []const []usize, target: []const i64) !i64 {
    const n = buttons.len;
    const m = target.len;

    if (n == 0) {
        for (target) |t| {
            if (t != 0) return 999999999;
        }
        return 0;
    }

    // Build augmented matrix [A | b]
    var aug = try allocator.alloc(f64, m * (n + 1));
    defer allocator.free(aug);
    @memset(aug, 0);

    for (buttons, 0..) |btn, j| {
        for (btn) |idx| {
            if (idx < m) {
                aug[idx * (n + 1) + j] = 1;
            }
        }
    }
    for (0..m) |i| {
        aug[i * (n + 1) + n] = @floatFromInt(target[i]);
    }

    // Gaussian elimination with partial pivoting to RREF
    var pivot_cols = try allocator.alloc(usize, m);
    defer allocator.free(pivot_cols);
    var num_pivots: usize = 0;

    var pivot_col: usize = 0;
    var pivot_row: usize = 0;

    while (pivot_col < n and pivot_row < m) {
        var max_val: f64 = 0;
        var max_row: usize = pivot_row;
        for (pivot_row..m) |ii| {
            const val = @abs(aug[ii * (n + 1) + pivot_col]);
            if (val > max_val) {
                max_val = val;
                max_row = ii;
            }
        }

        if (max_val < 1e-10) {
            pivot_col += 1;
            continue;
        }

        // Swap rows
        if (max_row != pivot_row) {
            for (0..(n + 1)) |j| {
                const tmp = aug[pivot_row * (n + 1) + j];
                aug[pivot_row * (n + 1) + j] = aug[max_row * (n + 1) + j];
                aug[max_row * (n + 1) + j] = tmp;
            }
        }

        // Scale pivot row
        const pivot_val = aug[pivot_row * (n + 1) + pivot_col];
        for (0..(n + 1)) |j| {
            aug[pivot_row * (n + 1) + j] /= pivot_val;
        }

        // Eliminate column
        for (0..m) |ii| {
            if (ii != pivot_row) {
                const factor = aug[ii * (n + 1) + pivot_col];
                for (0..(n + 1)) |j| {
                    aug[ii * (n + 1) + j] -= factor * aug[pivot_row * (n + 1) + j];
                }
            }
        }

        pivot_cols[num_pivots] = pivot_col;
        num_pivots += 1;
        pivot_row += 1;
        pivot_col += 1;
    }

    // Extract solution with free variables = 0
    var x = try allocator.alloc(f64, n);
    defer allocator.free(x);
    @memset(x, 0);

    for (0..num_pivots) |idx| {
        const row = num_pivots - 1 - idx;
        const col = pivot_cols[row];
        var val = aug[row * (n + 1) + n];
        for ((col + 1)..n) |j| {
            val -= aug[row * (n + 1) + j] * x[j];
        }
        x[col] = val;
    }

    // Round and sum
    var total: i64 = 0;
    for (x) |val| {
        const rounded = @as(i64, @intFromFloat(@round(val)));
        if (rounded < 0) return 999999999;
        total += rounded;
    }

    return total;
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdin = std.fs.File.stdin();
    const stdout = std.fs.File.stdout();

    var buttons = std.ArrayListUnmanaged([]usize){};
    defer {
        for (buttons.items) |btn| allocator.free(btn);
        buttons.deinit(allocator);
    }

    var target_vals = std.ArrayListUnmanaged(i64){};
    defer target_vals.deinit(allocator);

    var total: i64 = 0;

    const input = try stdin.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(input);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        for (buttons.items) |btn| allocator.free(btn);
        buttons.clearRetainingCapacity();

        try parseLine(allocator, trimmed, &buttons, &target_vals);

        const result = try solve(allocator, buttons.items, target_vals.items);
        total += result;
    }

    var out_buf: [64]u8 = undefined;
    var stdout_writer = stdout.writer(&out_buf);
    try stdout_writer.interface.print("{}\n", .{total});
    try stdout_writer.interface.flush();
}
