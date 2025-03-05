const std = @import("std");

const OrderRule = struct { value: usize, precedents: std.HashMap(usize, void) };

// From left to right compares if each number have a rule for the rigthwise elements
