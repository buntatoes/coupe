// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: Drop-in libgraphene-1.0 C ABI exports in V (gst-plugins-base GL parity).

module coupe

#flag -I@VMODROOT/src
#include "abi_types.h"
#include <stdlib.h>

@[typedef]
pub struct C.graphene_vec2_t {
pub mut:
	v [4]f32
}

@[typedef]
pub struct C.graphene_vec3_t {
pub mut:
	v [4]f32
}

@[typedef]
pub struct C.graphene_vec4_t {
pub mut:
	v [4]f32
}

@[typedef]
pub struct C.graphene_matrix_t {
pub mut:
	m [16]f32
}

@[typedef]
pub struct C.graphene_point3d_t {
pub mut:
	x f32
	y f32
	z f32
}

@[typedef]
pub struct C.graphene_quaternion_t {
pub mut:
	x f32
	y f32
	z f32
	w f32
}

@[typedef]
pub struct C.graphene_plane_t {
pub mut:
	normal   C.graphene_vec3_t
	constant f32
}

@[typedef]
pub struct C.graphene_ray_t {
pub mut:
	origin    C.graphene_vec3_t
	direction C.graphene_vec3_t
}

fn C.posix_memalign(memptr &voidptr, alignment uint, size uint) int

const g_x_axis = C.graphene_vec3_t{
	v: [f32(1.0), 0.0, 0.0, 0.0]!
}
const g_y_axis = C.graphene_vec3_t{
	v: [f32(0.0), 1.0, 0.0, 0.0]!
}
const g_z_axis = C.graphene_vec3_t{
	v: [f32(0.0), 0.0, 1.0, 0.0]!
}

@[inline]
fn to_vec3(v &C.graphene_vec3_t) Vec3 {
	return Vec3{
		value: [v.v[0], v.v[1], v.v[2], v.v[3]]!
	}
}

@[inline]
fn write_vec3(mut dst C.graphene_vec3_t, src Vec3) {
	dst.v[0] = src.value[0]
	dst.v[1] = src.value[1]
	dst.v[2] = src.value[2]
	dst.v[3] = src.value[3]
}

@[inline]
fn to_vec4(v &C.graphene_vec4_t) Vec4 {
	return Vec4{
		value: [v.v[0], v.v[1], v.v[2], v.v[3]]!
	}
}

@[inline]
fn write_vec4(mut dst C.graphene_vec4_t, src Vec4) {
	dst.v[0] = src.value[0]
	dst.v[1] = src.value[1]
	dst.v[2] = src.value[2]
	dst.v[3] = src.value[3]
}

@[inline]
fn to_matrix(m &C.graphene_matrix_t) Matrix {
	return Matrix.from_float(m.m)
}

@[inline]
fn write_matrix(mut dst C.graphene_matrix_t, src Matrix) {
	f := src.to_float()
	for i in 0 .. 16 {
		dst.m[i] = f[i]
	}
}

@[inline]
fn to_point3d(p &C.graphene_point3d_t) Point3D {
	return Point3D.init(p.x, p.y, p.z)
}

@[inline]
fn write_point3d(mut dst C.graphene_point3d_t, src Point3D) {
	dst.x = src.x
	dst.y = src.y
	dst.z = src.z
}

fn alloc_aligned16(size uint) voidptr {
	mut ptr := unsafe { nil }
	if C.posix_memalign(&ptr, 16, size) != 0 || ptr == unsafe { nil } {
		return unsafe { nil }
	}
	unsafe {
		C.memset(ptr, 0, size)
	}
	return ptr
}

@[export: 'graphene_vec2_init']
pub fn graphene_vec2_init(mut v C.graphene_vec2_t, x f32, y f32) &C.graphene_vec2_t {
	v.v[0] = x
	v.v[1] = y
	v.v[2] = 0.0
	v.v[3] = 0.0
	return unsafe { v }
}

@[export: 'graphene_vec2_get_x']
pub fn graphene_vec2_get_x(v &C.graphene_vec2_t) f32 {
	return v.v[0]
}

@[export: 'graphene_vec2_get_y']
pub fn graphene_vec2_get_y(v &C.graphene_vec2_t) f32 {
	return v.v[1]
}

@[export: 'graphene_vec3_alloc']
pub fn graphene_vec3_alloc() &C.graphene_vec3_t {
	return unsafe { &C.graphene_vec3_t(alloc_aligned16(sizeof(C.graphene_vec3_t))) }
}

@[export: 'graphene_vec3_free']
pub fn graphene_vec3_free(v &C.graphene_vec3_t) {
	if v != unsafe { nil } {
		C.free(v)
	}
}

@[export: 'graphene_vec3_init']
pub fn graphene_vec3_init(mut v C.graphene_vec3_t, x f32, y f32, z f32) &C.graphene_vec3_t {
	write_vec3(mut v, Vec3.init(x, y, z))
	return unsafe { v }
}

@[export: 'graphene_vec3_get_x']
pub fn graphene_vec3_get_x(v &C.graphene_vec3_t) f32 {
	return v.v[0]
}

@[export: 'graphene_vec3_get_y']
pub fn graphene_vec3_get_y(v &C.graphene_vec3_t) f32 {
	return v.v[1]
}

@[export: 'graphene_vec3_get_z']
pub fn graphene_vec3_get_z(v &C.graphene_vec3_t) f32 {
	return v.v[2]
}

@[export: 'graphene_vec3_dot']
pub fn graphene_vec3_dot(a &C.graphene_vec3_t, b &C.graphene_vec3_t) f32 {
	return to_vec3(a).dot(to_vec3(b))
}

@[export: 'graphene_vec3_cross']
pub fn graphene_vec3_cross(a &C.graphene_vec3_t, b &C.graphene_vec3_t, mut res C.graphene_vec3_t) {
	write_vec3(mut res, to_vec3(a).cross(to_vec3(b)))
}

@[export: 'graphene_vec3_normalize']
pub fn graphene_vec3_normalize(v &C.graphene_vec3_t, mut res C.graphene_vec3_t) {
	write_vec3(mut res, to_vec3(v).normalize())
}

@[export: 'graphene_vec3_x_axis']
pub fn graphene_vec3_x_axis() &C.graphene_vec3_t {
	return unsafe { &g_x_axis }
}

@[export: 'graphene_vec3_y_axis']
pub fn graphene_vec3_y_axis() &C.graphene_vec3_t {
	return unsafe { &g_y_axis }
}

@[export: 'graphene_vec3_z_axis']
pub fn graphene_vec3_z_axis() &C.graphene_vec3_t {
	return unsafe { &g_z_axis }
}

@[export: 'graphene_vec4_init']
pub fn graphene_vec4_init(mut v C.graphene_vec4_t, x f32, y f32, z f32, w f32) &C.graphene_vec4_t {
	write_vec4(mut v, Vec4.init(x, y, z, w))
	return unsafe { v }
}

@[export: 'graphene_vec4_get_x']
pub fn graphene_vec4_get_x(v &C.graphene_vec4_t) f32 {
	return v.v[0]
}

@[export: 'graphene_vec4_get_y']
pub fn graphene_vec4_get_y(v &C.graphene_vec4_t) f32 {
	return v.v[1]
}

@[export: 'graphene_vec4_get_z']
pub fn graphene_vec4_get_z(v &C.graphene_vec4_t) f32 {
	return v.v[2]
}

@[export: 'graphene_vec4_get_w']
pub fn graphene_vec4_get_w(v &C.graphene_vec4_t) f32 {
	return v.v[3]
}

@[export: 'graphene_matrix_alloc']
pub fn graphene_matrix_alloc() &C.graphene_matrix_t {
	return unsafe { &C.graphene_matrix_t(alloc_aligned16(sizeof(C.graphene_matrix_t))) }
}

@[export: 'graphene_matrix_free']
pub fn graphene_matrix_free(m &C.graphene_matrix_t) {
	if m != unsafe { nil } {
		C.free(m)
	}
}

@[export: 'graphene_matrix_init_identity']
pub fn graphene_matrix_init_identity(mut m C.graphene_matrix_t) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.identity())
	return unsafe { m }
}

@[export: 'graphene_matrix_init_from_float']
pub fn graphene_matrix_init_from_float(mut m C.graphene_matrix_t, v &f32) &C.graphene_matrix_t {
	for i in 0 .. 16 {
		unsafe {
			m.m[i] = v[i]
		}
	}
	return unsafe { m }
}

@[export: 'graphene_matrix_to_float']
pub fn graphene_matrix_to_float(m &C.graphene_matrix_t, out &f32) {
	for i in 0 .. 16 {
		unsafe {
			mut p := &f32(out)
			p[i] = m.m[i]
		}
	}
}

@[export: 'graphene_matrix_init_translate']
pub fn graphene_matrix_init_translate(mut m C.graphene_matrix_t, p &C.graphene_point3d_t) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_translation(p.x, p.y, p.z))
	return unsafe { m }
}

@[export: 'graphene_matrix_init_scale']
pub fn graphene_matrix_init_scale(mut m C.graphene_matrix_t, sx f32, sy f32, sz f32) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_scale(sx, sy, sz))
	return unsafe { m }
}

@[export: 'graphene_matrix_init_perspective']
pub fn graphene_matrix_init_perspective(mut m C.graphene_matrix_t, fovy f32, aspect f32, z_near f32, z_far f32) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_perspective(fovy, aspect, z_near, z_far))
	return unsafe { m }
}

@[export: 'graphene_matrix_init_ortho']
pub fn graphene_matrix_init_ortho(mut m C.graphene_matrix_t, left f32, right f32, top f32, bottom f32, z_near f32, z_far f32) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_ortho(left, right, top, bottom, z_near, z_far))
	return unsafe { m }
}

@[export: 'graphene_matrix_init_rotate']
pub fn graphene_matrix_init_rotate(mut m C.graphene_matrix_t, angle f32, axis &C.graphene_vec3_t) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_rotate(angle, to_vec3(axis)))
	return unsafe { m }
}

@[export: 'graphene_matrix_init_look_at']
pub fn graphene_matrix_init_look_at(mut m C.graphene_matrix_t, eye &C.graphene_vec3_t, center &C.graphene_vec3_t, up &C.graphene_vec3_t) &C.graphene_matrix_t {
	write_matrix(mut m, Matrix.from_look_at(to_vec3(eye), to_vec3(center), to_vec3(up)))
	return unsafe { m }
}

@[export: 'graphene_matrix_translate']
pub fn graphene_matrix_translate(mut m C.graphene_matrix_t, pos &C.graphene_point3d_t) {
	t := Matrix.from_translation(pos.x, pos.y, pos.z)
	write_matrix(mut m, t.multiply(to_matrix(m)))
}

@[export: 'graphene_matrix_scale']
pub fn graphene_matrix_scale(mut m C.graphene_matrix_t, sx f32, sy f32, sz f32) {
	s := Matrix.from_scale(sx, sy, sz)
	write_matrix(mut m, s.multiply(to_matrix(m)))
}

@[export: 'graphene_matrix_rotate']
pub fn graphene_matrix_rotate(mut m C.graphene_matrix_t, angle f32, axis &C.graphene_vec3_t) {
	r := Matrix.from_rotate(angle, to_vec3(axis))
	write_matrix(mut m, r.multiply(to_matrix(m)))
}

@[export: 'graphene_matrix_multiply']
pub fn graphene_matrix_multiply(a &C.graphene_matrix_t, b &C.graphene_matrix_t, mut res C.graphene_matrix_t) {
	write_matrix(mut res, to_matrix(a).multiply(to_matrix(b)))
}

@[export: 'graphene_matrix_transpose']
pub fn graphene_matrix_transpose(m &C.graphene_matrix_t, mut res C.graphene_matrix_t) {
	write_matrix(mut res, to_matrix(m).transpose())
}

@[export: 'graphene_matrix_inverse']
pub fn graphene_matrix_inverse(m &C.graphene_matrix_t, mut res C.graphene_matrix_t) bool {
	if inv := to_matrix(m).inverse() {
		write_matrix(mut res, inv)
		return true
	}
	return false
}

@[export: 'graphene_matrix_transform_vec3']
pub fn graphene_matrix_transform_vec3(m &C.graphene_matrix_t, v &C.graphene_vec3_t, mut res C.graphene_vec3_t) {
	write_vec3(mut res, to_matrix(m).transform_vec3(to_vec3(v)))
}

@[export: 'graphene_matrix_transform_vec4']
pub fn graphene_matrix_transform_vec4(m &C.graphene_matrix_t, v &C.graphene_vec4_t, mut res C.graphene_vec4_t) {
	write_vec4(mut res, to_matrix(m).transform_vec4(to_vec4(v)))
}

@[export: 'graphene_matrix_transform_point3d']
pub fn graphene_matrix_transform_point3d(m &C.graphene_matrix_t, p &C.graphene_point3d_t, mut res C.graphene_point3d_t) {
	t := to_matrix(m).transform_point3d(p.x, p.y, p.z)
	write_point3d(mut res, Point3D.init(t[0], t[1], t[2]))
}

@[export: 'graphene_matrix_is_identity']
pub fn graphene_matrix_is_identity(m &C.graphene_matrix_t) bool {
	return to_matrix(m).is_identity()
}

@[export: 'graphene_point3d_init']
pub fn graphene_point3d_init(mut p C.graphene_point3d_t, x f32, y f32, z f32) &C.graphene_point3d_t {
	write_point3d(mut p, Point3D.init(x, y, z))
	return unsafe { p }
}

@[export: 'graphene_point3d_scale']
pub fn graphene_point3d_scale(p &C.graphene_point3d_t, factor f32, mut res C.graphene_point3d_t) {
	write_point3d(mut res, to_point3d(p).scale(factor))
}

@[export: 'graphene_plane_init_from_points']
pub fn graphene_plane_init_from_points(mut p C.graphene_plane_t, a &C.graphene_point3d_t, b &C.graphene_point3d_t, c &C.graphene_point3d_t) &C.graphene_plane_t {
	pl := Plane.from_points(to_point3d(a), to_point3d(b), to_point3d(c))
	write_vec3(mut p.normal, pl.normal)
	p.constant = pl.constant
	return unsafe { p }
}

@[export: 'graphene_ray_init_from_vec3']
pub fn graphene_ray_init_from_vec3(mut r C.graphene_ray_t, origin &C.graphene_vec3_t, direction &C.graphene_vec3_t) &C.graphene_ray_t {
	o := if origin != unsafe { nil } { ?Vec3(to_vec3(origin)) } else { ?Vec3(none) }
	d := if direction != unsafe { nil } { ?Vec3(to_vec3(direction)) } else { ?Vec3(none) }
	ray := Ray.from_vec3(o, d)
	write_vec3(mut r.origin, ray.origin)
	write_vec3(mut r.direction, ray.direction)
	return unsafe { r }
}

@[export: 'graphene_ray_get_distance_to_plane']
pub fn graphene_ray_get_distance_to_plane(r &C.graphene_ray_t, p &C.graphene_plane_t) f32 {
	ray := Ray{
		origin: to_vec3(&r.origin)
		direction: to_vec3(&r.direction)
	}
	plane := Plane{
		normal: to_vec3(&p.normal)
		constant: p.constant
	}
	return ray.distance_to_plane(plane)
}

@[export: 'graphene_ray_get_position_at']
pub fn graphene_ray_get_position_at(r &C.graphene_ray_t, t f32, mut res C.graphene_point3d_t) {
	ray := Ray{
		origin: to_vec3(&r.origin)
		direction: to_vec3(&r.direction)
	}
	write_point3d(mut res, ray.position_at(t))
}

@[export: 'graphene_quaternion_init_identity']
pub fn graphene_quaternion_init_identity(mut q C.graphene_quaternion_t) &C.graphene_quaternion_t {
	id := Quaternion.identity()
	q.x = id.x
	q.y = id.y
	q.z = id.z
	q.w = id.w
	return unsafe { q }
}

@[export: 'graphene_quaternion_to_matrix']
pub fn graphene_quaternion_to_matrix(q &C.graphene_quaternion_t, mut m C.graphene_matrix_t) {
	quat := Quaternion{
		x: q.x
		y: q.y
		z: q.z
		w: q.w
	}
	write_matrix(mut m, quat.to_matrix())
}
