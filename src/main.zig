const std = @import("std");
const bits = @import("bits_printing.zig");
const base64_encoder = @import("base64_encoder.zig");

pub fn main() !void {
    base64_encoder.base64_encoder("the quick brown fox jumps over the brown fence.");
}
