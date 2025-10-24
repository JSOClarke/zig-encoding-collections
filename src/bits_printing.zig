const std = @import("std");

// This function prints the bits from a given data type
pub fn print_bits(comptime T: type, bytes: T, allocator: std.mem.Allocator) ![]u8 {
    const bits_size = @bitSizeOf(T);
    const ShiftType = std.math.Log2Int(T);
    var result = try allocator.alloc(u8, bits_size);
    // std.debug.print("[", .{});
    for (0..bits_size) |i| {
        const shift_amount: ShiftType = @intCast(bits_size - 1 - i);
        const bit: u1 = @intCast((bytes >> shift_amount) & 1);
        std.debug.print("{}", .{bit});
        result[i] = if (bit == 1) '1' else '0';
    }

    return result;
}

test "test print bits on u3 " {
    const result = try print_bits(u3, 7, std.testing.allocator);

    defer std.testing.allocator.free(result);
    try std.testing.expectEqualStrings("111", result);
}
test "test print bits on u8 " {
    const result = try print_bits(u8, 15, std.testing.allocator);

    defer std.testing.allocator.free(result);
    try std.testing.expectEqualStrings("00001111", result);
}
