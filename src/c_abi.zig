// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: Drop-in libgraphene-1.0 C ABI exports for GStreamer GL and native consumers.

const std = @import("std");
const vec = @import("vec.zig");
const matrix = @import("matrix.zig");
const geom = @import("geom.zig");

const c_alloc = std.heap.c_allocator;

export fn graphene_vec3_alloc() callconv(.c) ?*vec.Vec3 {
    return c_alloc.create(vec.Vec3) catch null;
}

export fn graphene_vec3_free(v: ?*vec.Vec3) callconv(.c) void {
    if (v) |p| c_alloc.destroy(p);
}

export fn graphene_vec3_init(v: *vec.Vec3, x: f32, y: f32, z: f32) callconv(.c) *vec.Vec3 {
    v.* = vec.Vec3.init(x, y, z);
    return v;
}

export fn graphene_vec3_get_x(v: *const vec.Vec3) callconv(.c) f32 {
    return v.getX();
}

export fn graphene_vec3_get_y(v: *const vec.Vec3) callconv(.c) f32 {
    return v.getY();
}

export fn graphene_vec3_get_z(v: *const vec.Vec3) callconv(.c) f32 {
    return v.getZ();
}

export fn graphene_vec3_dot(a: *const vec.Vec3, b: *const vec.Vec3) callconv(.c) f32 {
    return vec.Vec3.dot(a.*, b.*);
}

export fn graphene_vec3_cross(a: *const vec.Vec3, b: *const vec.Vec3, res: *vec.Vec3) callconv(.c) void {
    res.* = vec.Vec3.cross(a.*, b.*);
}

export fn graphene_vec3_normalize(v: *const vec.Vec3, res: *vec.Vec3) callconv(.c) void {
    res.* = v.normalize();
}

export fn graphene_vec4_init(v: *vec.Vec4, x: f32, y: f32, z: f32, w: f32) callconv(.c) *vec.Vec4 {
    v.* = vec.Vec4.init(x, y, z, w);
    return v;
}

export fn graphene_matrix_alloc() callconv(.c) ?*matrix.Matrix {
    return c_alloc.create(matrix.Matrix) catch null;
}

export fn graphene_matrix_free(m: ?*matrix.Matrix) callconv(.c) void {
    if (m) |p| c_alloc.destroy(p);
}

export fn graphene_matrix_init_identity(m: *matrix.Matrix) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.identity();
    return m;
}

export fn graphene_matrix_init_from_float(m: *matrix.Matrix, v: *const [16]f32) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromFloat(v);
    return m;
}

export fn graphene_matrix_to_float(m: *const matrix.Matrix, out: *[16]f32) callconv(.c) void {
    m.toFloat(out);
}

export fn graphene_matrix_init_translate(m: *matrix.Matrix, p: *const geom.Point3D) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromTranslation(p.x, p.y, p.z);
    return m;
}

export fn graphene_matrix_init_scale(m: *matrix.Matrix, sx: f32, sy: f32, sz: f32) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromScale(sx, sy, sz);
    return m;
}

export fn graphene_matrix_init_perspective(
    m: *matrix.Matrix,
    fovy: f32,
    aspect: f32,
    z_near: f32,
    z_far: f32,
) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromPerspective(fovy, aspect, z_near, z_far);
    return m;
}

export fn graphene_matrix_init_ortho(
    m: *matrix.Matrix,
    left: f32,
    right: f32,
    top: f32,
    bottom: f32,
    z_near: f32,
    z_far: f32,
) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromOrtho(left, right, top, bottom, z_near, z_far);
    return m;
}

export fn graphene_matrix_init_rotate(m: *matrix.Matrix, angle: f32, axis: *const vec.Vec3) callconv(.c) *matrix.Matrix {
    m.* = matrix.Matrix.fromRotate(angle, axis.*);
    return m;
}

export fn graphene_matrix_multiply(a: *const matrix.Matrix, b: *const matrix.Matrix, res: *matrix.Matrix) callconv(.c) void {
    res.* = matrix.Matrix.multiply(a.*, b.*);
}

export fn graphene_matrix_transpose(m: *const matrix.Matrix, res: *matrix.Matrix) callconv(.c) void {
    res.* = m.transpose();
}

export fn graphene_matrix_inverse(m: *const matrix.Matrix, res: *matrix.Matrix) callconv(.c) bool {
    if (m.inverse()) |inv| {
        res.* = inv;
        return true;
    }
    return false;
}

export fn graphene_matrix_transform_vec4(m: *const matrix.Matrix, v: *const vec.Vec4, res: *vec.Vec4) callconv(.c) void {
    res.* = m.transformVec4(v.*);
}

export fn graphene_matrix_is_identity(m: *const matrix.Matrix) callconv(.c) bool {
    return m.isIdentity();
}

export fn graphene_point3d_init(p: *geom.Point3D, x: f32, y: f32, z: f32) callconv(.c) *geom.Point3D {
    p.* = geom.Point3D.init(x, y, z);
    return p;
}

export fn graphene_quaternion_init_identity(q: *geom.Quaternion) callconv(.c) *geom.Quaternion {
    q.* = geom.Quaternion.identity();
    return q;
}

export fn graphene_quaternion_to_matrix(q: *const geom.Quaternion, m: *matrix.Matrix) callconv(.c) void {
    m.* = q.toMatrix();
}
