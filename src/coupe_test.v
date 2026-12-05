// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes

module coupe

import math

fn approx_eq(a f32, b f32, eps f32) bool {
	return math.abs(a - b) <= eps
}

fn test_vec3_cross_dot_normalize() {
	x := Vec3.init(1.0, 0.0, 0.0)
	y := Vec3.init(0.0, 1.0, 0.0)
	z := x.cross(y)
	assert z.near(Vec3.init(0.0, 0.0, 1.0), f32(1e-6))
	assert approx_eq(x.dot(y), 0.0, f32(1e-6))
	assert approx_eq(Vec3.init(3.0, 4.0, 0.0).normalize().length(), 1.0, f32(1e-6))
}

fn test_matrix_multiply_translate_look_at_inverse() {
	t := Matrix.from_translation(3.0, -5.0, 7.0)
	s := Matrix.from_scale(2.0, 4.0, 0.5)
	m := s.multiply(t)
	inv := m.inverse() or {
		assert false
		return
	}
	prod := m.multiply(inv)
	assert prod.is_identity()

	pt := t.transform_point3d(1.0, 2.0, 3.0)
	assert approx_eq(pt[0], 4.0, f32(1e-5))
	assert approx_eq(pt[1], -3.0, f32(1e-5))
	assert approx_eq(pt[2], 10.0, f32(1e-5))

	view := Matrix.from_look_at(Vec3.init(0.0, 0.0, 5.0), Vec3.init(0.0, 0.0, 0.0),
		Vec3.init(0.0, 1.0, 0.0))
	assert view.inverse() != none
}

fn test_plane_and_ray_intersection() {
	plane := Plane.from_points(Point3D.init(0.0, 0.0, 0.0), Point3D.init(1.0, 0.0, 0.0),
		Point3D.init(0.0, 1.0, 0.0))
	ray := Ray.from_vec3(Vec3.init(2.0, 3.0, 10.0), Vec3.init(0.0, 0.0, -1.0))
	dist := ray.distance_to_plane(plane)
	assert approx_eq(dist, 10.0, f32(1e-5))
	hit := ray.position_at(dist)
	assert approx_eq(hit.x, 2.0, f32(1e-5))
	assert approx_eq(hit.y, 3.0, f32(1e-5))
	assert approx_eq(hit.z, 0.0, f32(1e-5))
}

fn test_quaternion_identity_to_matrix() {
	q := Quaternion.identity()
	assert q.to_matrix().is_identity()
}
