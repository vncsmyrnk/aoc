const std = @import("std");

pub fn main() !void {
    const file = try std.fs.cwd().openFile("input.txt", .{});
    defer file.close();

    var allocator = std.heap.page_allocator;
    const file_size = try file.getEndPos();
    const buffer = try allocator.alloc(u8, file_size);
    defer allocator.free(buffer);

    _ = try file.readAll(buffer);

    var lines = std.ArrayList([]const u8).init(allocator);
    defer lines.deinit();

    var iter = std.mem.split(u8, buffer, "\n");
    while (iter.next()) |line| {
        if (line.len == 0) continue;
        try lines.append(line);
    }

    const chars: []const []const u8 = try lines.toOwnedSlice();
    const occurences = countXMASOccurrences(chars);
    std.debug.print("{}\n", .{occurences});
}

fn countXMASOccurrences(chars: []const []const u8) usize {
    var matches: usize = 0;
    for (chars, 0..) |row, row_index| {
        for (row, 0..) |item, column_index| {
            if (item != 'A') {
                continue;
            }

            const horizontalBoundaryValid = row_index >= 1 and row_index < chars.len - 1;
            if (!horizontalBoundaryValid) {
                continue;
            }

            const verticalBoundaryValid = column_index >= 1 and column_index < chars[row_index].len - 1;
            if (!verticalBoundaryValid) {
                continue;
            }

            const leftUpChar = chars[row_index - 1][column_index - 1];
            const leftDownChar = chars[row_index + 1][column_index - 1];
            const rightUpChar = chars[row_index - 1][column_index + 1];
            const rightDownChar = chars[row_index + 1][column_index + 1];
            const ascendentMatch = (leftUpChar == 'M' and rightDownChar == 'S') or (leftUpChar == 'S' and rightDownChar == 'M');
            const descendentMatch = (leftDownChar == 'M' and rightUpChar == 'S') or (leftDownChar == 'S' and rightUpChar == 'M');
            const match = ascendentMatch and descendentMatch;
            if (match) {
                matches += 1;
            }
        }
    }
    return matches;
}

test "simple match" {
    const chars = &.{
        &.{ 'Z', 'Z', 'Z', 'Z' },
        &.{ 'M', 'Z', 'M', 'Z' },
        &.{ 'Z', 'A', 'Z', 'Z' },
        &.{ 'S', 'Z', 'S', 'Z' },
        &.{ 'Z', 'Z', 'Z', 'Z' },
    };

    const result = countXMASOccurrences(chars);
    try std.testing.expect(result == 1);
}

test "overlapping matches" {
    const chars = &.{
        &.{ 'Z', 'Z', 'Z', 'Z' },
        &.{ 'M', 'S', 'M', 'M' },
        &.{ 'Z', 'A', 'A', 'Z' },
        &.{ 'S', 'S', 'S', 'M' },
        &.{ 'Z', 'Z', 'Z', 'Z' },
    };

    const result = countXMASOccurrences(chars);
    try std.testing.expect(result == 2);
}

test "various matches" {
    const chars = &.{
        &.{ '.', 'M', '.', 'S', '.', '.', '.', '.', '.', '.' },
        &.{ '.', '.', 'A', '.', '.', 'M', 'S', 'M', 'S', '.' },
        &.{ '.', 'M', '.', 'S', '.', 'M', 'A', 'A', '.', '.' },
        &.{ '.', '.', 'A', '.', 'A', 'S', 'M', 'S', 'M', '.' },
        &.{ '.', 'M', '.', 'S', '.', 'M', '.', '.', '.', '.' },
        &.{ '.', '.', '.', '.', '.', '.', '.', '.', '.', '.' },
        &.{ 'S', '.', 'S', '.', 'S', '.', 'S', '.', 'S', '.' },
        &.{ '.', 'A', '.', 'A', '.', 'A', '.', 'A', '.', '.' },
        &.{ 'M', '.', 'M', '.', 'M', '.', 'M', '.', 'M', '.' },
        &.{ '.', '.', '.', '.', '.', '.', '.', '.', '.', '.' },
    };

    const result = countXMASOccurrences(chars);
    try std.testing.expect(result == 9);
}
