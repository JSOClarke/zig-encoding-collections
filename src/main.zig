const std = @import("std");
const bits = @import("bits_printing.zig");
const base64_encoder = @import("base64_encoder.zig");

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    // Loop over all 0..8 to inspect all of the bit values
    var allocator = std.heap.page_allocator;
    // const number: u8 = 15;
    const smallu3: u3 = 7;
    // var timer = try std.time.Timer.start();
    // print_bits(u3, smallu3);

    const result = try bits.print_bits(u3, smallu3, allocator);
    std.debug.print("{s}", .{result});
    // const result = try print_bits(u8, number, allocator);
    defer allocator.free(result);
}
