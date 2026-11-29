// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: Geometry primitives (Point, Point3D, Size, Rect, Quaternion, Box, Sphere).

const std = @import("std");
const vec = @import("vec.zig");
const matrix = @import("matrix.zig");

pub const Point = extern struct {
    x: f32 = 0,
    y: f32 = 0,

    pub fn init(x: f32, y: f32) Point {
        return .{ .x = x, .y = y };
    }

    pub fn distance(a: Point, b: Point) f32 {
        const dx = a.x - b.x;
        const dy = a.y - b.y;
        return @sqrt(dx * dx + dy * dy);
    }
};

pub const Point3D = extern struct {
    x: f32 = 0,
    y: f32 = 0,
    z: f32 = 0,

    pub fn init(x: f32, y: f32, z: f32) Point3D {
        return .{ .x = x, .y = y, .z = z };
    }

    pub fn toVec3(self: Point3D) vec.Vec3 {
        return vec.Vec3.init(self.x, self.y, self.z);
    }

    pub fn scale(self: Point3D, factor: f32) Point3D {
        return init(self.x * factor, self.y * factor, self.z * factor);
    }
};

pub const Size = extern struct {
    width: f32 = 0,
    height: f32 = 0,

    pub fn init(w: f32, h: f32) Size {
        return .{ .width = w, .height = h };
    }
};

pub const Rect = extern struct {
    origin: Point = .{},
    size: Size = .{},

    pub fn init(x: f32, y: f32, w: f32, h: f32) Rect {
        return .{ .origin = Point.init(x, y), .size = Size.init(w, h) };
    }

    pub fn containsPoint(self: Rect, p: Point) bool {
        return p.x >= self.origin.x and p.x <= self.origin.x + self.size.width and
            p.y >= self.origin.y and p.y <= self.origin.y + self.size.height;
    }
};

pub const Quaternion = extern struct {
    x: f32 = 0,
    y: f32 = 0,
    z: f32 = 0,
    w: f32 = 1,

    pub fn identity() Quaternion {
        return .{ .x = 0, .y = 0, .z = 0, .w = 1 };
    }

    pub fn normalize(self: Quaternion) Quaternion {
        const len = @sqrt(self.x * self.x + self.y * self.y + self.z * self.z + self.w * self.w);
        if (len == 0) return identity();
        return .{ .x = self.x / len, .y = self.y / len, .z = self.z / len, .w = self.w / len };
    }

    pub fn multiply(a: Quaternion, b: Quaternion) Quaternion {
        return .{
            .x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
            .y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
            .z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
            .w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
        };
    }

    pub fn toMatrix(self: Quaternion) matrix.Matrix {
        const q = self.normalize();
        const xx = q.x * q.x;
        const yy = q.y * q.y;
        const zz = q.z * q.z;
        const xy = q.x * q.y;
        const xz = q.x * q.z;
        const yz = q.y * q.z;
        const wx = q.w * q.x;
        const wy = q.w * q.y;
        const wz = q.w * q.z;
        return .{
            .x = .{ 1 - 2 * (yy + zz), 2 * (xy + wz), 2 * (xz - wy), 0 },
            .y = .{ 2 * (xy - wz), 1 - 2 * (xx + zz), 2 * (yz + wx), 0 },
            .z = .{ 2 * (xz + wy), 2 * (yz - wx), 1 - 2 * (xx + yy), 0 },
            .w = .{ 0, 0, 0, 1 },
        };
    }
};

pub const Box = extern struct {
    min: vec.Vec3 = vec.Vec3.zero(),
    max: vec.Vec3 = vec.Vec3.zero(),

    pub fn init(min_p: Point3D, max_p: Point3D) Box {
        return .{ .min = min_p.toVec3(), .max = max_p.toVec3() };
    }
};

pub const Sphere = extern struct {
    center: vec.Vec3 = vec.Vec3.zero(),
    radius: f32 = 0,
};

pub const Plane = extern struct {
    normal: vec.Vec3 = vec.Vec3.init(0, 0, 1),
    constant: f32 = 0,

    pub fn fromPoints(a: Point3D, b: Point3D, c: Point3D) Plane {
        const va = a.toVec3();
        const ab = vec.Vec3.sub(b.toVec3(), va);
        const ac = vec.Vec3.sub(c.toVec3(), va);
        const n = vec.Vec3.cross(ab, ac).normalize();
        const d = -vec.Vec3.dot(n, va);
        return .{ .normal = n, .constant = d };
    }
};

pub const Ray = extern struct {
    origin: vec.Vec3 = vec.Vec3.zero(),
    direction: vec.Vec3 = vec.Vec3.init(0, 0, -1),

    pub fn fromVec3(origin: ?vec.Vec3, direction: ?vec.Vec3) Ray {
        return .{
            .origin = origin orelse vec.Vec3.zero(),
            .direction = if (direction) |d| d.normalize() else vec.Vec3.zero(),
        };
    }

    pub fn distanceToPlane(self: Ray, p: Plane) f32 {
        const denom = vec.Vec3.dot(p.normal, self.direction);
        if (@abs(denom) < 1e-12) return std.math.inf(f32);
        const t = -(vec.Vec3.dot(p.normal, self.origin) + p.constant) / denom;
        return if (t >= 0.0) t else std.math.inf(f32);
    }

    pub fn positionAt(self: Ray, t: f32) Point3D {
        const p = vec.Vec3.add(self.origin, self.direction.scale(t));
        return Point3D.init(p.getX(), p.getY(), p.getZ());
    }
};
