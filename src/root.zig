// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: From-scratch SIMD 2D/3D/4D vector, matrix, and geometry library in Zig
// with drop-in libgraphene-1.0 C ABI compatibility.

const std = @import("std");

pub const vec = @import("vec.zig");
pub const matrix = @import("matrix.zig");
pub const geom = @import("geom.zig");
pub const c_abi = @import("c_abi.zig");

pub const Vec2 = vec.Vec2;
pub const Vec3 = vec.Vec3;
pub const Vec4 = vec.Vec4;
pub const Matrix = matrix.Matrix;
pub const Point = geom.Point;
pub const Point3D = geom.Point3D;
pub const Size = geom.Size;
pub const Rect = geom.Rect;
pub const Quaternion = geom.Quaternion;
pub const Box = geom.Box;
pub const Sphere = geom.Sphere;
pub const Plane = geom.Plane;
pub const Ray = geom.Ray;

comptime {
    _ = c_abi;
}

test "Vec3 cross, dot, and normalize" {
    const x = Vec3.init(1, 0, 0);
    const y = Vec3.init(0, 1, 0);
    const z = Vec3.cross(x, y);
    try std.testing.expect(Vec3.near(z, Vec3.init(0, 0, 1), 1e-6));
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), Vec3.dot(x, y), 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), Vec3.init(3, 4, 0).normalize().length(), 1e-6);
}

test "Matrix multiply, translate, look_at, transform_point3d, and inverse round-trip" {
    const t = Matrix.fromTranslation(3, -5, 7);
    const s = Matrix.fromScale(2, 4, 0.5);
    const m = Matrix.multiply(s, t);
    const inv = m.inverse().?;
    const prod = Matrix.multiply(m, inv);
    try std.testing.expect(prod.isIdentity());

    const pt = t.transformPoint3D(1, 2, 3);
    try std.testing.expectApproxEqAbs(@as(f32, 4.0), pt[0], 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, -3.0), pt[1], 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, 10.0), pt[2], 1e-5);

    const view = Matrix.fromLookAt(Vec3.init(0, 0, 5), Vec3.init(0, 0, 0), Vec3.init(0, 1, 0));
    try std.testing.expect(view.inverse() != null);
}

test "Plane and Ray intersection" {
    const plane = Plane.fromPoints(
        Point3D.init(0, 0, 0),
        Point3D.init(1, 0, 0),
        Point3D.init(0, 1, 0),
    );
    const ray = Ray.fromVec3(Vec3.init(2, 3, 10), Vec3.init(0, 0, -1));
    const dist = ray.distanceToPlane(plane);
    try std.testing.expectApproxEqAbs(@as(f32, 10.0), dist, 1e-5);
    const hit = ray.positionAt(dist);
    try std.testing.expectApproxEqAbs(@as(f32, 2.0), hit.x, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, 3.0), hit.y, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0), hit.z, 1e-5);
}

test "Quaternion identity toMatrix" {
    const q = Quaternion.identity();
    try std.testing.expect(q.toMatrix().isIdentity());
}
