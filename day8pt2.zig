// Day 8 Part 2: Complete Circuit Connection
// Continue connecting junction boxes until all are in a single circuit. Find the last
// connection needed to unify all components and compute the product of the X coordinates
// of those final two junction boxes. Uses Union-Find to track component merging.

const std = @import("std");

const Point = struct {
    x: i32,
    y: i32,
    z: i32,
};

const Edge = struct {
    i: usize,
    j: usize,
    dist_sq: i64,
};

fn distSquared(a: Point, b: Point) i64 {
    const dx: i64 = a.x - b.x;
    const dy: i64 = a.y - b.y;
    const dz: i64 = a.z - b.z;
    return dx * dx + dy * dy + dz * dz;
}

const UnionFind = struct {
    parent: []usize,
    size: []usize,

    fn init(allocator: std.mem.Allocator, n: usize) !UnionFind {
        const parent = try allocator.alloc(usize, n);
        const size = try allocator.alloc(usize, n);
        for (0..n) |i| {
            parent[i] = i;
            size[i] = 1;
        }
        return UnionFind{ .parent = parent, .size = size };
    }

    fn deinit(self: *UnionFind, allocator: std.mem.Allocator) void {
        allocator.free(self.parent);
        allocator.free(self.size);
    }

    fn find(self: *UnionFind, x: usize) usize {
        if (self.parent[x] != x) {
            self.parent[x] = self.find(self.parent[x]);
        }
        return self.parent[x];
    }

    fn unite(self: *UnionFind, x: usize, y: usize) bool {
        var rx = self.find(x);
        var ry = self.find(y);
        if (rx == ry) return false;

        if (self.size[rx] < self.size[ry]) {
            const tmp = rx;
            rx = ry;
            ry = tmp;
        }

        self.parent[ry] = rx;
        self.size[rx] += self.size[ry];
        return true;
    }
};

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

    const content = try file.readToEndAlloc(allocator, 10 * 1024 * 1024);
    defer allocator.free(content);

    var points: [4096]Point = undefined;
    var point_count: usize = 0;

    var lines = std.mem.splitScalar(u8, content, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, &std.ascii.whitespace);
        if (trimmed.len == 0) continue;

        var parts = std.mem.splitScalar(u8, trimmed, ',');
        const x = try std.fmt.parseInt(i32, parts.next().?, 10);
        const y = try std.fmt.parseInt(i32, parts.next().?, 10);
        const z = try std.fmt.parseInt(i32, parts.next().?, 10);

        points[point_count] = Point{ .x = x, .y = y, .z = z };
        point_count += 1;
    }

    const edges_buf = try allocator.alloc(Edge, (point_count * (point_count - 1)) / 2);
    defer allocator.free(edges_buf);
    var edge_count: usize = 0;

    for (points[0..point_count], 0..) |p1, i| {
        for (points[i + 1 .. point_count], i + 1..) |p2, j| {
            edges_buf[edge_count] = Edge{
                .i = i,
                .j = j,
                .dist_sq = distSquared(p1, p2),
            };
            edge_count += 1;
        }
    }

    std.mem.sort(Edge, edges_buf[0..edge_count], {}, struct {
        fn lessThan(_: void, a: Edge, b: Edge) bool {
            return a.dist_sq < b.dist_sq;
        }
    }.lessThan);

    var uf = try UnionFind.init(allocator, point_count);
    defer uf.deinit(allocator);

    var last_i: usize = 0;
    var last_j: usize = 0;
    var components: usize = point_count;

    for (edges_buf[0..edge_count]) |edge| {
        if (uf.unite(edge.i, edge.j)) {
            components -= 1;
            last_i = edge.i;
            last_j = edge.j;
            if (components == 1) break;
        }
    }

    const result = @as(i64, points[last_i].x) * @as(i64, points[last_j].x);
    std.debug.print("Result: {d}\n", .{result});
}
