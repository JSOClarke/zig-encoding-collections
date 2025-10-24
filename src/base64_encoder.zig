const std = @import("std");
const assert = @import("std").testing;
const BASE64_ALPHABET: []const u8 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

pub fn char_at(index: u8) !u8 {
    if (index >= 64) return error.Outofbounds;
    return BASE64_ALPHABET[index];
}

pub fn base64_encoder(input_string: []const u8) void {
    // buffer
    const output_size = (input_string.len + 2) / 3 * 4;
    var output_string: [output_size]u8 = undefined;
    // var buffer_chunk: [3]u8 = undefined;
    const start = 0;
    var end = @min(start + 3, input_string.len);
    while (start < input_string.len) : (start += 3) {}

    // Add padding once at the end
    const padding_right = input_string.len % 3;
    if (padding_right == 1) {
        output_string[output_size - 1] = '=';
        output_string[output_size - 2] = '=';
    }
    if (padding_right == 2) {
        output_string[output_size - 1] = '=';
    }
}

pub fn chunk_encoder(input_chunk: [3]u8) [4]u8 {
    var output_chunk: [4]u8 = undefined;
    // const oc_mask_1 = 0b00110000;
    const oc_mask_1 = (input_chunk[0] << 4) & 0b00110000;
    const oc_mask_2 = (input_chunk[1] << 2) & 0b00111100;
    const oc_mask_3 = 0b00111111;

    output_chunk[0] = input_chunk[0] >> 2;
    output_chunk[1] = (input_chunk[1] >> 4) | oc_mask_1;
    output_chunk[2] = (input_chunk[2] >> 6) | oc_mask_2;
    output_chunk[3] = input_chunk[2] & oc_mask_3;
    return output_chunk;
}

test "Get char from provided position -SUCCESS" {
    const result = try char_at(0);
    try assert.expectEqual('A', result);
}

test "Get char from provided position - Out-of-bounds" {
    try assert.expectError(error.Outofbounds, char_at(67));
}

test "test chunk encoder - SUCCESS" {
    const input_chunk: [3]u8 = [3]u8{ 255, 255, 255 };
    const result = chunk_encoder(input_chunk);
    try assert.expectEqual([4]u8{ 63, 63, 63, 63 }, result);
}
