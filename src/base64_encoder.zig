const std = @import("std");
const assert = @import("std").testing;

pub const base64 = struct {
    _alphabet: []const u8 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",

    pub fn init() base64 {
        return base64{};
    }
    // Returns the char found at the provided position given the table
    pub fn char_at(self: base64, index: u8) !u8 {
        if (index >= 64) return error.Outofbounds;
        return self._alphabet[index];
    }

    pub fn chunk_encoder(self: base64, input_chunk: [3]u8) [4]u8 {
        _ = self;
        var result_chunk: [4]u8 = undefined;
        // var result_chunk: [4]u8 = undefined;
        // const oc_mask_1 = 0b00110000;
        const oc_mask_1 = (input_chunk[0] << 4) & 0b00110000;
        const oc_mask_2 = (input_chunk[1] << 2) & 0b00111100;
        const oc_mask_3 = 0b00111111;

        result_chunk[0] = input_chunk[0] >> 2;
        result_chunk[1] = (input_chunk[1] >> 4) | oc_mask_1;
        result_chunk[2] = (input_chunk[2] >> 6) | oc_mask_2;
        result_chunk[3] = input_chunk[2] & oc_mask_3;

        return result_chunk;
    }
    pub fn encode(self: base64, input_string: []const u8, allocator: std.mem.Allocator) ![]u8 {
        // buffer
        const output_size = (input_string.len + 2) / 3 * 4;

        var output_string = try allocator.alloc(u8, output_size);

        // var output_string: [output_size]u8 = undefined;
        var i: usize = 0;
        var out_pos: usize = 0;
        while (i < input_string.len) {
            var buffer_input: [3]u8 = [3]u8{ 0, 0, 0 };

            var buffer_index: usize = 0;
            while (buffer_index < buffer_input.len and i < input_string.len) {
                buffer_input[buffer_index] = input_string[i];
                buffer_index += 1;
                i += 1;
            }
            var j: usize = 0;
            const output_chunk = self.chunk_encoder(buffer_input);
            // std.debug.print("Output chunk, {any}", .{output_chunk});
            var converted_chunk: [4]u8 = undefined;
            for (0..converted_chunk.len) |k| {
                converted_chunk[k] = try self.char_at(output_chunk[k]);
            }

            while (j < converted_chunk.len) {
                if (out_pos >= output_string.len) {
                    return error.OutputBufferTooSmall; // Or panic in debug
                }
                output_string[out_pos] = converted_chunk[j];
                out_pos += 1;
                j += 1;
            }

            // std.debug.print("buffer, {any}, with size {}\n", .{ buffer_input, buffer_input.len });
        }
        // Add padding once at the end
        const padding_right = input_string.len % 3;
        if (padding_right == 1) {
            output_string[output_size - 1] = '=';
            output_string[output_size - 2] = '=';
        }
        if (padding_right == 2) {
            output_string[output_size - 1] = '=';
        }

        return output_string;
    }
};

test "Get char from provided position -SUCCESS" {
    var base64_test = base64{};
    const result = try base64_test.char_at(0);
    // const result = try char_at(0);
    try assert.expectEqual('A', result);
}

test "Get char from provided position - Out-of-bounds" {
    var base64_test = base64{};

    try assert.expectError(error.Outofbounds, base64_test.char_at(67));
}

test "test chunk encoder - SUCCESS" {
    var base64_test = base64{};

    const input_chunk: [3]u8 = [3]u8{ 255, 255, 255 };
    const result = base64_test.chunk_encoder(input_chunk);
    try assert.expectEqual([4]u8{ 63, 63, 63, 63 }, result);
}

test "test baseencoder - Success" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.encode("Jordan", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Sm9yZGFu";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}
test "test baseencoder - Success with 1 padding =" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.encode("Jorda", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Sm9yZGE=";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}
test "test baseencoder - Success with 2 padding =" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.encode("J", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Sg==";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}

test "test baseencoder - Long string - Success" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.encode("thequickbrownfox hides in its cage", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "dGhlcXVpY2ticm93bmZveCBoaWRlcyBpbiBpdHMgY2FnZQ==";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}
