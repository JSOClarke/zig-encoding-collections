const std = @import("std");
const assert = @import("std").testing;
const print_bits = @import("bits_printing.zig").print_bits;
const buf_h = @import("buffer_helper.zig");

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
        const output_size = (input_string.len + 2) / 3 * 4;

        var output_string = try allocator.alloc(u8, output_size);

        var o: usize = 0;
        var h: usize = 0;
        while (o < input_string.len) {
            var buff: [3]u8 = [3]u8{ 0, 0, 0 };
            o += buf_h.read_to_buffer(u8, input_string, &buff, o);

            var encoded_chunk = self.chunk_encoder(buff);
            for (0..encoded_chunk.len) |i| {
                encoded_chunk[i] = try self.char_at(encoded_chunk[i]);
            }

            h += buf_h.append_to_output(u8, output_string, &encoded_chunk, h);
        }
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

    pub fn decode(self: base64, encoded_string: []const u8, allocator: std.mem.Allocator) ![]u8 {
        std.debug.print("input : ,{any}\n", .{encoded_string});
        var padding_count: u8 = 0;
        for (0..2) |i| {
            if (encoded_string[encoded_string.len - 1 - i] == '=') {
                padding_count += 1;
            }
        }
        std.debug.print("padding count,{}", .{padding_count});

        // outpuit string
        const output_size = encoded_string.len / 4 * 3 - padding_count;
        std.debug.print("output size: {}", .{output_size});

        const output_string = try allocator.alloc(u8, output_size);

        var i: usize = 0;
        var out_pos: usize = 0;

        while (i < encoded_string.len and out_pos < output_size) {
            var buff: [4]u8 = [4]u8{ 0, 0, 0, 0 };
            i += buf_h.read_to_buffer(u8, encoded_string, &buff, i);
            for (0..buff.len) |j| {
                buff[j] = try self.bit_at(buff[j]);
            }
            std.debug.print("current buff: {any}\n", .{buff});
            var decode_chunk = self.chunk_decoder(buff);
            out_pos += buf_h.append_to_output(u8, output_string, &decode_chunk, out_pos);
            std.debug.print("output string ,{any}\n", .{output_string});
        }

        return output_string;
    }

    pub fn chunk_decoder(self: base64, encoded_chunk: [4]u8) [3]u8 {
        // We need to create the new
        _ = self;
        var decoded_chunk: [3]u8 = undefined;
        const mask_0 = encoded_chunk[1] >> 4 & 0b00000011;
        const mask_1 = encoded_chunk[2] >> 2 & 0b00001111;
        decoded_chunk[0] = (encoded_chunk[0] << 2) | mask_0;
        decoded_chunk[1] = (encoded_chunk[1] << 4) | mask_1;
        decoded_chunk[2] = (encoded_chunk[2] << 6) | encoded_chunk[3];
        return decoded_chunk;
    }

    pub fn bit_at(self: base64, b64_encoded_char: u8) !u8 {
        if (b64_encoded_char == '=') {
            return 0b00000000;
        }
        var count: u8 = 0;
        for (self._alphabet) |char| {
            if (b64_encoded_char == char) {
                return count;
            }
            count += 1;
        }
        return error.CharNotFound;
    }
};

test "test base64-decoder - Success" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.decode("Sm9yZGFu", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Jordan";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}

test "test base64-decoder - Success - 3" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.decode("Sm9yZGFu", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Jordan";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}

test "test base64-decoder - Success - longer" {
    var b64_test = base64{};
    const allocator = std.testing.allocator;
    const result = try b64_test.decode("Sm9yZGE=", allocator);
    defer allocator.free(result);
    const expected: []const u8 = "Jorda";
    std.debug.print("Result, {s}\n", .{result});
    std.debug.print("Expected, {s}\n", .{expected});

    try assert.expectEqualStrings(expected, result);
}

test "test chunk-decoder - success" {
    var b64 = base64{};
    const input: [4]u8 = [4]u8{ 63, 63, 63, 63 };
    const result = b64.chunk_decoder(input);
    const expected: [3]u8 = [3]u8{ 255, 255, 255 };
    std.debug.print("Result, {any}\n", .{result});
    std.debug.print("Expected, {any}\n", .{expected});
    try assert.expectEqual(expected, result);
}

test "test chunk-decoder - success -varied" {
    var b64 = base64{};
    const input: [4]u8 = [4]u8{ 19, 22, 5, 46 };
    const result = b64.chunk_decoder(input);
    const expected: [3]u8 = [3]u8{ 77, 97, 110 };
    std.debug.print("Result, {any}\n", .{result});
    std.debug.print("Expected, {any}\n", .{expected});
    try assert.expectEqual(expected, result);
}

test "test bit_at reverse of (char_at) - Success" {
    var b64 = base64{};
    const result = try b64.bit_at('B');
    try assert.expectEqual(1, result);
}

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

test "chunk-decoder - varied" {
    var b64 = base64{};

    // TWFu -> Man
    const t_w_f_u: [4]u8 = [4]u8{ 19, 22, 5, 46 };
    const res1 = b64.chunk_decoder(t_w_f_u);
    const want1: [3]u8 = [3]u8{ 77, 97, 110 };
    try assert.expectEqual(want1, res1);
}
