// Day 10: Factory - Button Press Optimization
// Configure indicator lights by pressing buttons that toggle specific lights via XOR.
// Uses meet-in-the-middle algorithm: enumerate 2^(n/2) subsets for first half of buttons,
// then for each second half subset calculate which first half is needed to reach the target.
// Works in GF(2) where everything is XOR operations. Most of the code is parsing logic.

const std = @import("std");

const Allocator = std.mem.Allocator;

fn parseLine(allocator: Allocator, line: []const u8, buttons: *std.ArrayListUnmanaged([]usize), target_bits: *u16) !void {
    target_bits.* = 0;

    var i: usize = 0;
    while (i < line.len and line[i] != '[') : (i += 1) {}
    i += 1;
    var bit_pos: u4 = 0;
    while (i < line.len and line[i] != ']') : (i += 1) {
        if (line[i] == '#') {
            target_bits.* |= @as(u16, 1) << bit_pos;
        }
        bit_pos += 1;
    }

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
            break;
        } else {
            i += 1;
        }
    }
}

fn solve(allocator: Allocator, buttons: []const []usize, target_bits: u16) !usize {
    const num_buttons = buttons.len;
    if (num_buttons == 0) {
        return if (target_bits == 0) 0 else 999999;
    }

    var button_masks = try allocator.alloc(u16, num_buttons);
    defer allocator.free(button_masks);

    for (buttons, 0..) |btn, j| {
        var mask: u16 = 0;
        for (btn) |idx| {
            if (idx < 16) {
                mask |= @as(u16, 1) << @intCast(idx);
            }
        }
        button_masks[j] = mask;
    }

    const half = num_buttons / 2;
    const first_half = half;
    const second_half = num_buttons - half;

    var first_map = std.AutoHashMapUnmanaged(u16, usize){};
    defer first_map.deinit(allocator);

    var mask1: usize = 0;
    while (mask1 < (@as(usize, 1) << @intCast(first_half))) : (mask1 += 1) {
        var result: u16 = 0;
        var presses: usize = 0;
        for (0..first_half) |j| {
            if ((mask1 >> @intCast(j)) & 1 == 1) {
                result ^= button_masks[j];
                presses += 1;
            }
        }
        const entry = first_map.getPtr(result);
        if (entry) |e| {
            if (presses < e.*) e.* = presses;
        } else {
            try first_map.put(allocator, result, presses);
        }
    }

    var min_presses: usize = 999999;
    var mask2: usize = 0;
    while (mask2 < (@as(usize, 1) << @intCast(second_half))) : (mask2 += 1) {
        var result: u16 = 0;
        var presses: usize = 0;
        for (0..second_half) |j| {
            if ((mask2 >> @intCast(j)) & 1 == 1) {
                result ^= button_masks[first_half + j];
                presses += 1;
            }
        }
        const needed = target_bits ^ result;
        if (first_map.get(needed)) |first_presses| {
            const total = presses + first_presses;
            if (total < min_presses) min_presses = total;
        }
    }

    return min_presses;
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

    var total: usize = 0;

    const input = try stdin.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(input);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        var target_bits: u16 = 0;

        for (buttons.items) |btn| allocator.free(btn);
        buttons.clearRetainingCapacity();

        try parseLine(allocator, trimmed, &buttons, &target_bits);

        const result = try solve(allocator, buttons.items, target_bits);
        total += result;
    }

    var out_buf: [64]u8 = undefined;
    var stdout_writer = stdout.writer(&out_buf);
    try stdout_writer.interface.print("{}\n", .{total});
    try stdout_writer.interface.flush();
}
