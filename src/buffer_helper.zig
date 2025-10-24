const std = @import("std");

// reads into a then buffer and returns the amount that was read.
pub fn read_to_buffer(comptime T: type, slice: []const u8, buff: []u8, start_index: usize) usize {
    const remaining = slice.len - start_index;
    const chunk_size = @min(buff.len, remaining);

    std.mem.copyForwards(T, buff[0..chunk_size], slice[start_index .. start_index + chunk_size]);
    return chunk_size;
}

pub fn append_to_output(comptime T: type, output: []u8, buff: []u8, start: usize) usize {
    const remaining = output.len - start;
    const chunk_size = @min(remaining, buff.len);
    std.mem.copyForwards(T, output[start .. start + chunk_size], buff[0..chunk_size]);
    return chunk_size;
}

test "test read_to_buffer" {
    const input: []const u8 = "jordan";
    var buffer: [3]u8 = undefined;
    const amount_read = read_to_buffer(u8, input, &buffer, 0);
    std.debug.print("amount read: {}\n", .{amount_read});
}

test "test read_to_buffer loop" {
    const input: []const u8 = "jordan";
    var buffer: [3]u8 = undefined;
    var i: usize = 0;
    while (i < input.len) {
        i += read_to_buffer(u8, input, &buffer, i);
        std.debug.print("buffer, {s}\n", .{buffer});
    }
    std.debug.print("Finished\n", .{});
}
test "test append_to_output" {
    var output: [10]u8 = undefined;
    var buffer: [3]u8 = [3]u8{ 12, 24, 55 };

    _ = append_to_output(u8, &output, &buffer, 0);
    std.debug.print("output post, {any}", .{output});
}
test "test append_to_output - loop" {
    var output: [10]u8 = undefined;
    var buffer: [3]u8 = [3]u8{ 12, 24, 55 };
    var i: usize = 0;
    while (i < output.len) {
        i += append_to_output(u8, &output, &buffer, i);
    }
    std.debug.print("output post, {any}", .{output});
}
