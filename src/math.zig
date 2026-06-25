const std = @import("std");

// --- Scalar operations ---

export fn kmath_lerp(a: f64, b: f64, t: f64) f64 {
    return a + (b - a) * t;
}

export fn kmath_clamp(x: f64, lo: f64, hi: f64) f64 {
    return @max(lo, @min(hi, x));
}

export fn kmath_deg_to_rad(deg: f64) f64 {
    return deg * std.math.pi / 180.0;
}

export fn kmath_rad_to_deg(rad: f64) f64 {
    return rad * 180.0 / std.math.pi;
}

// --- Two-element vector operations ---

export fn kmath_dot2(x1: f64, y1: f64, x2: f64) f64 {
    return x1 * x2 + y1 * 0; // partial; combined with dot2b
    // Split across two calls due to 4-param FFI limit
}

// Full dot product for 2D vectors
export fn kmath_dot2d(x1: f64, y1: f64, x2: f64, y2: f64) f64 {
    return x1 * x2 + y1 * y2;
}

export fn kmath_mag2d(x: f64, y: f64) f64 {
    return std.math.sqrt(x * x + y * y);
}

export fn kmath_mag3d(x: f64, y: f64, z: f64) f64 {
    return std.math.sqrt(x * x + y * y + z * z);
}

export fn kmath_dist2d(x1: f64, y1: f64, x2: f64, y2: f64) f64 {
    const dx = x2 - x1;
    const dy = y2 - y1;
    return std.math.sqrt(dx * dx + dy * dy);
}

// --- Statistics (accumulator pattern) ---
// Since FFI has a 4-param limit, statistics use an accumulator:
// call kmath_stats_reset(), then kmath_stats_push(x) for each value,
// then read results with kmath_stats_mean() etc.

var stats_sum: f64 = 0;
var stats_sum_sq: f64 = 0;
var stats_count: u64 = 0;
var stats_min: f64 = std.math.inf(f64);
var stats_max: f64 = -std.math.inf(f64);

export fn kmath_stats_reset() void {
    stats_sum = 0;
    stats_sum_sq = 0;
    stats_count = 0;
    stats_min = std.math.inf(f64);
    stats_max = -std.math.inf(f64);
}

export fn kmath_stats_push(x: f64) void {
    stats_sum += x;
    stats_sum_sq += x * x;
    stats_count += 1;
    if (x < stats_min) stats_min = x;
    if (x > stats_max) stats_max = x;
}

export fn kmath_stats_count() c_long {
    return @intCast(stats_count);
}

export fn kmath_stats_mean() f64 {
    if (stats_count == 0) return 0;
    return stats_sum / @as(f64, @floatFromInt(stats_count));
}

export fn kmath_stats_variance() f64 {
    if (stats_count == 0) return 0;
    const n: f64 = @floatFromInt(stats_count);
    const mean = stats_sum / n;
    return stats_sum_sq / n - mean * mean;
}

export fn kmath_stats_std_dev() f64 {
    return std.math.sqrt(kmath_stats_variance());
}

export fn kmath_stats_min() f64 {
    return stats_min;
}

export fn kmath_stats_max() f64 {
    return stats_max;
}

export fn kmath_stats_sum() f64 {
    return stats_sum;
}
