// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: SIMD 2D/3D/4D vector primitives built from scratch in Zig.

const std = @import("std");

pub const F32x4 = @Vector(4, f32);

pub const Vec2 = extern struct {
    value: [4]f32 align(16) = .{ 0, 0, 0, 0 },

    pub fn init(x: f32, y: f32) Vec2 {
        return .{ .value = .{ x, y, 0, 0 } };
    }

    pub fn zero() Vec2 {
        return .{ .value = .{ 0, 0, 0, 0 } };
    }

    pub fn one() Vec2 {
        return .{ .value = .{ 1, 1, 0, 0 } };
    }

    inline fn simd(self: Vec2) F32x4 {
        return self.value;
    }

    pub fn getX(self: Vec2) f32 {
        return self.value[0];
    }

    pub fn getY(self: Vec2) f32 {
        return self.value[1];
    }

    pub fn add(a: Vec2, b: Vec2) Vec2 {
        const s = a.simd() + b.simd();
        return .{ .value = .{ s[0], s[1], 0, 0 } };
    }

    pub fn sub(a: Vec2, b: Vec2) Vec2 {
        const d = a.simd() - b.simd();
        return .{ .value = .{ d[0], d[1], 0, 0 } };
    }

    pub fn mul(a: Vec2, b: Vec2) Vec2 {
        const p = a.simd() * b.simd();
        return .{ .value = .{ p[0], p[1], 0, 0 } };
    }

    pub fn scale(self: Vec2, factor: f32) Vec2 {
        const p = self.simd() * @as(F32x4, @splat(factor));
        return .{ .value = .{ p[0], p[1], 0, 0 } };
    }

    pub fn dot(a: Vec2, b: Vec2) f32 {
        const p = a.simd() * b.simd();
        return p[0] + p[1];
    }

    pub fn length(self: Vec2) f32 {
        return @sqrt(dot(self, self));
    }

    pub fn normalize(self: Vec2) Vec2 {
        const len = self.length();
        if (len == 0) return zero();
        return self.scale(1.0 / len);
    }

    pub fn near(a: Vec2, b: Vec2, eps: f32) bool {
        return @abs(a.value[0] - b.value[0]) <= eps and @abs(a.value[1] - b.value[1]) <= eps;
    }
};

pub const Vec3 = extern struct {
    value: [4]f32 align(16) = .{ 0, 0, 0, 0 },

    pub fn init(x: f32, y: f32, z: f32) Vec3 {
        return .{ .value = .{ x, y, z, 0 } };
    }

    pub fn zero() Vec3 {
        return .{ .value = .{ 0, 0, 0, 0 } };
    }

    pub fn one() Vec3 {
        return .{ .value = .{ 1, 1, 1, 0 } };
    }

    inline fn simd(self: Vec3) F32x4 {
        return self.value;
    }

    pub fn getX(self: Vec3) f32 {
        return self.value[0];
    }

    pub fn getY(self: Vec3) f32 {
        return self.value[1];
    }

    pub fn getZ(self: Vec3) f32 {
        return self.value[2];
    }

    pub fn add(a: Vec3, b: Vec3) Vec3 {
        const s = a.simd() + b.simd();
        return .{ .value = .{ s[0], s[1], s[2], 0 } };
    }

    pub fn sub(a: Vec3, b: Vec3) Vec3 {
        const d = a.simd() - b.simd();
        return .{ .value = .{ d[0], d[1], d[2], 0 } };
    }

    pub fn mul(a: Vec3, b: Vec3) Vec3 {
        const p = a.simd() * b.simd();
        return .{ .value = .{ p[0], p[1], p[2], 0 } };
    }

    pub fn scale(self: Vec3, factor: f32) Vec3 {
        const p = self.simd() * @as(F32x4, @splat(factor));
        return .{ .value = .{ p[0], p[1], p[2], 0 } };
    }

    pub fn dot(a: Vec3, b: Vec3) f32 {
        const p = a.simd() * b.simd();
        return p[0] + p[1] + p[2];
    }

    pub fn cross(a: Vec3, b: Vec3) Vec3 {
        const ax = a.value[0];
        const ay = a.value[1];
        const az = a.value[2];
        const bx = b.value[0];
        const by = b.value[1];
        const bz = b.value[2];
        return init(
            ay * bz - az * by,
            az * bx - ax * bz,
            ax * by - ay * bx,
        );
    }

    pub fn length(self: Vec3) f32 {
        return @sqrt(dot(self, self));
    }

    pub fn normalize(self: Vec3) Vec3 {
        const len = self.length();
        if (len == 0) return zero();
        return self.scale(1.0 / len);
    }

    pub fn near(a: Vec3, b: Vec3, eps: f32) bool {
        return @abs(a.value[0] - b.value[0]) <= eps and
            @abs(a.value[1] - b.value[1]) <= eps and
            @abs(a.value[2] - b.value[2]) <= eps;
    }
};

pub const Vec4 = extern struct {
    value: [4]f32 align(16) = .{ 0, 0, 0, 0 },

    pub fn init(x: f32, y: f32, z: f32, w: f32) Vec4 {
        return .{ .value = .{ x, y, z, w } };
    }

    pub fn zero() Vec4 {
        return .{ .value = .{ 0, 0, 0, 0 } };
    }

    pub fn one() Vec4 {
        return .{ .value = .{ 1, 1, 1, 1 } };
    }

    inline fn simd(self: Vec4) F32x4 {
        return self.value;
    }

    pub fn getX(self: Vec4) f32 {
        return self.value[0];
    }

    pub fn getY(self: Vec4) f32 {
        return self.value[1];
    }

    pub fn getZ(self: Vec4) f32 {
        return self.value[2];
    }

    pub fn getW(self: Vec4) f32 {
        return self.value[3];
    }

    pub fn add(a: Vec4, b: Vec4) Vec4 {
        return .{ .value = a.simd() + b.simd() };
    }

    pub fn sub(a: Vec4, b: Vec4) Vec4 {
        return .{ .value = a.simd() - b.simd() };
    }

    pub fn mul(a: Vec4, b: Vec4) Vec4 {
        return .{ .value = a.simd() * b.simd() };
    }

    pub fn scale(self: Vec4, factor: f32) Vec4 {
        return .{ .value = self.simd() * @as(F32x4, @splat(factor)) };
    }

    pub fn dot(a: Vec4, b: Vec4) f32 {
        return @reduce(.Add, a.simd() * b.simd());
    }

    pub fn length(self: Vec4) f32 {
        return @sqrt(dot(self, self));
    }

    pub fn normalize(self: Vec4) Vec4 {
        const len = self.length();
        if (len == 0) return zero();
        return self.scale(1.0 / len);
    }

    pub fn near(a: Vec4, b: Vec4, eps: f32) bool {
        inline for (0..4) |i| {
            if (@abs(a.value[i] - b.value[i]) > eps) return false;
        }
        return true;
    }
};
