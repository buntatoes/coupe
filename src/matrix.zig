// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: 4x4 SIMD matrix operations (graphene_matrix_t layout compatible).

const std = @import("std");
const vec = @import("vec.zig");

pub const F32x4 = vec.F32x4;

/// 4x4 matrix matching `graphene_simd4x4f_t` (64 bytes, 16-byte aligned).
pub const Matrix = extern struct {
    x: [4]f32 align(16) = .{ 1, 0, 0, 0 },
    y: [4]f32 align(16) = .{ 0, 1, 0, 0 },
    z: [4]f32 align(16) = .{ 0, 0, 1, 0 },
    w: [4]f32 align(16) = .{ 0, 0, 0, 1 },

    pub fn identity() Matrix {
        return .{};
    }

    pub fn fromFloat(v: *const [16]f32) Matrix {
        return .{
            .x = .{ v[0], v[1], v[2], v[3] },
            .y = .{ v[4], v[5], v[6], v[7] },
            .z = .{ v[8], v[9], v[10], v[11] },
            .w = .{ v[12], v[13], v[14], v[15] },
        };
    }

    pub fn toFloat(self: Matrix, out: *[16]f32) void {
        out[0..4].* = self.x;
        out[4..8].* = self.y;
        out[8..12].* = self.z;
        out[12..16].* = self.w;
    }

    pub fn fromTranslation(tx: f32, ty: f32, tz: f32) Matrix {
        return .{
            .x = .{ 1, 0, 0, 0 },
            .y = .{ 0, 1, 0, 0 },
            .z = .{ 0, 0, 1, 0 },
            .w = .{ tx, ty, tz, 1 },
        };
    }

    pub fn fromScale(sx: f32, sy: f32, sz: f32) Matrix {
        return .{
            .x = .{ sx, 0, 0, 0 },
            .y = .{ 0, sy, 0, 0 },
            .z = .{ 0, 0, sz, 0 },
            .w = .{ 0, 0, 0, 1 },
        };
    }

    pub fn fromPerspective(fovy_deg: f32, aspect: f32, z_near: f32, z_far: f32) Matrix {
        const fovy_rad = fovy_deg * (std.math.pi / 180.0);
        const f = 1.0 / @tan(fovy_rad * 0.5);
        const nf = 1.0 / (z_near - z_far);
        return .{
            .x = .{ f / aspect, 0, 0, 0 },
            .y = .{ 0, f, 0, 0 },
            .z = .{ 0, 0, (z_far + z_near) * nf, -1 },
            .w = .{ 0, 0, (2.0 * z_far * z_near) * nf, 0 },
        };
    }

    pub fn fromOrtho(left: f32, right: f32, top: f32, bottom: f32, z_near: f32, z_far: f32) Matrix {
        const dx = right - left;
        const dy = top - bottom;
        const dz = z_far - z_near;
        return .{
            .x = .{ 2.0 / dx, 0, 0, 0 },
            .y = .{ 0, 2.0 / dy, 0, 0 },
            .z = .{ 0, 0, -2.0 / dz, 0 },
            .w = .{ -(right + left) / dx, -(top + bottom) / dy, -(z_far + z_near) / dz, 1 },
        };
    }

    pub fn fromRotate(angle_deg: f32, axis: vec.Vec3) Matrix {
        const n = axis.normalize();
        const rad = angle_deg * (std.math.pi / 180.0);
        const c = @cos(rad);
        const s = @sin(rad);
        const t = 1.0 - c;
        const ax = n.getX();
        const ay = n.getY();
        const az = n.getZ();
        return .{
            .x = .{ t * ax * ax + c, t * ax * ay + s * az, t * ax * az - s * ay, 0 },
            .y = .{ t * ax * ay - s * az, t * ay * ay + c, t * ay * az + s * ax, 0 },
            .z = .{ t * ax * az + s * ay, t * ay * az - s * ax, t * az * az + c, 0 },
            .w = .{ 0, 0, 0, 1 },
        };
    }

    pub fn fromLookAt(eye: vec.Vec3, center: vec.Vec3, up: vec.Vec3) Matrix {
        const z = vec.Vec3.sub(eye, center).normalize();
        const x = vec.Vec3.cross(up, z).normalize();
        const y = vec.Vec3.cross(z, x);
        return .{
            .x = .{ x.getX(), y.getX(), z.getX(), 0 },
            .y = .{ x.getY(), y.getY(), z.getY(), 0 },
            .z = .{ x.getZ(), y.getZ(), z.getZ(), 0 },
            .w = .{ -vec.Vec3.dot(x, eye), -vec.Vec3.dot(y, eye), -vec.Vec3.dot(z, eye), 1 },
        };
    }

    pub fn transformVec3(self: Matrix, v: vec.Vec3) vec.Vec3 {
        const r = self.transformVec4(vec.Vec4.init(v.getX(), v.getY(), v.getZ(), 0.0));
        return vec.Vec3.init(r.getX(), r.getY(), r.getZ());
    }

    pub fn transformPoint3D(self: Matrix, px: f32, py: f32, pz: f32) [3]f32 {
        const r = self.transformVec4(vec.Vec4.init(px, py, pz, 1.0));
        const w = r.getW();
        if (@abs(w) > 1e-12 and @abs(w - 1.0) > 1e-6) {
            return .{ r.getX() / w, r.getY() / w, r.getZ() / w };
        }
        return .{ r.getX(), r.getY(), r.getZ() };
    }

    pub fn multiply(a: Matrix, b: Matrix) Matrix {
        const mulRow = struct {
            fn f(r: [4]f32, m: Matrix) [4]f32 {
                const bx: F32x4 = m.x;
                const by: F32x4 = m.y;
                const bz: F32x4 = m.z;
                const bw: F32x4 = m.w;
                return @as(F32x4, @splat(r[0])) * bx +
                    @as(F32x4, @splat(r[1])) * by +
                    @as(F32x4, @splat(r[2])) * bz +
                    @as(F32x4, @splat(r[3])) * bw;
            }
        }.f;
        return .{
            .x = mulRow(a.x, b),
            .y = mulRow(a.y, b),
            .z = mulRow(a.z, b),
            .w = mulRow(a.w, b),
        };
    }

    pub fn transpose(self: Matrix) Matrix {
        return .{
            .x = .{ self.x[0], self.y[0], self.z[0], self.w[0] },
            .y = .{ self.x[1], self.y[1], self.z[1], self.w[1] },
            .z = .{ self.x[2], self.y[2], self.z[2], self.w[2] },
            .w = .{ self.x[3], self.y[3], self.z[3], self.w[3] },
        };
    }

    pub fn transformVec4(self: Matrix, v: vec.Vec4) vec.Vec4 {
        const vx: F32x4 = @splat(v.value[0]);
        const vy: F32x4 = @splat(v.value[1]);
        const vz: F32x4 = @splat(v.value[2]);
        const vw: F32x4 = @splat(v.value[3]);
        const mx: F32x4 = self.x;
        const my: F32x4 = self.y;
        const mz: F32x4 = self.z;
        const mw: F32x4 = self.w;
        return .{ .value = vx * mx + vy * my + vz * mz + vw * mw };
    }

    pub fn isIdentity(self: Matrix) bool {
        return self.near(identity(), 1e-5);
    }

    pub fn near(a: Matrix, b: Matrix, eps: f32) bool {
        const rows_a = [4][4]f32{ a.x, a.y, a.z, a.w };
        const rows_b = [4][4]f32{ b.x, b.y, b.z, b.w };
        for (rows_a, rows_b) |ra, rb| {
            inline for (0..4) |i| {
                if (@abs(ra[i] - rb[i]) > eps) return false;
            }
        }
        return true;
    }

    pub fn inverse(self: Matrix) ?Matrix {
        var m: [16]f32 = undefined;
        self.toFloat(&m);
        var inv: [16]f32 = undefined;

        inv[0] = m[5] * m[10] * m[15] - m[5] * m[11] * m[14] - m[9] * m[6] * m[15] + m[9] * m[7] * m[14] + m[13] * m[6] * m[11] - m[13] * m[7] * m[10];
        inv[4] = -m[4] * m[10] * m[15] + m[4] * m[11] * m[14] + m[8] * m[6] * m[15] - m[8] * m[7] * m[14] - m[12] * m[6] * m[11] + m[12] * m[7] * m[10];
        inv[8] = m[4] * m[9] * m[15] - m[4] * m[11] * m[13] - m[8] * m[5] * m[15] + m[8] * m[7] * m[13] + m[12] * m[5] * m[11] - m[12] * m[7] * m[9];
        inv[12] = -m[4] * m[9] * m[14] + m[4] * m[10] * m[13] + m[8] * m[5] * m[14] - m[8] * m[6] * m[13] - m[12] * m[5] * m[10] + m[12] * m[6] * m[9];

        inv[1] = -m[1] * m[10] * m[15] + m[1] * m[11] * m[14] + m[9] * m[2] * m[15] - m[9] * m[3] * m[14] - m[13] * m[2] * m[11] + m[13] * m[3] * m[10];
        inv[5] = m[0] * m[10] * m[15] - m[0] * m[11] * m[14] - m[8] * m[2] * m[15] + m[8] * m[3] * m[14] + m[12] * m[2] * m[11] - m[12] * m[3] * m[10];
        inv[9] = -m[0] * m[9] * m[15] + m[0] * m[11] * m[13] + m[8] * m[1] * m[15] - m[8] * m[3] * m[13] - m[12] * m[1] * m[11] + m[12] * m[3] * m[9];
        inv[13] = m[0] * m[9] * m[14] - m[0] * m[10] * m[13] - m[8] * m[1] * m[14] + m[8] * m[2] * m[13] + m[12] * m[1] * m[10] - m[12] * m[2] * m[9];

        inv[2] = m[1] * m[6] * m[15] - m[1] * m[7] * m[14] - m[5] * m[2] * m[15] + m[5] * m[3] * m[14] + m[13] * m[2] * m[7] - m[13] * m[3] * m[6];
        inv[6] = -m[0] * m[6] * m[15] + m[0] * m[7] * m[14] + m[4] * m[2] * m[15] - m[4] * m[3] * m[14] - m[12] * m[2] * m[7] + m[12] * m[3] * m[6];
        inv[10] = m[0] * m[5] * m[15] - m[0] * m[7] * m[13] - m[4] * m[1] * m[15] + m[4] * m[3] * m[13] + m[12] * m[1] * m[7] - m[12] * m[3] * m[5];
        inv[14] = -m[0] * m[5] * m[14] + m[0] * m[6] * m[13] + m[4] * m[1] * m[14] - m[4] * m[2] * m[13] - m[12] * m[1] * m[6] + m[12] * m[2] * m[5];

        inv[3] = -m[1] * m[6] * m[11] + m[1] * m[7] * m[10] + m[5] * m[2] * m[11] - m[5] * m[3] * m[10] - m[9] * m[2] * m[7] + m[9] * m[3] * m[6];
        inv[7] = m[0] * m[6] * m[11] - m[0] * m[7] * m[10] - m[4] * m[2] * m[11] + m[4] * m[3] * m[10] + m[8] * m[2] * m[7] - m[8] * m[3] * m[6];
        inv[11] = -m[0] * m[5] * m[11] + m[0] * m[7] * m[9] + m[4] * m[1] * m[11] - m[4] * m[3] * m[9] - m[8] * m[1] * m[7] + m[8] * m[3] * m[5];
        inv[15] = m[0] * m[5] * m[10] - m[0] * m[6] * m[9] - m[4] * m[1] * m[10] + m[4] * m[2] * m[9] + m[8] * m[1] * m[6] - m[8] * m[2] * m[5];

        const det = m[0] * inv[0] + m[1] * inv[4] + m[2] * inv[8] + m[3] * inv[12];
        if (@abs(det) < 1e-12) return null;
        const inv_det = 1.0 / det;
        for (&inv) |*elem| elem.* *= inv_det;
        return fromFloat(&inv);
    }
};
