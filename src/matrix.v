// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: 4x4 matrix operations (graphene_matrix_t layout compatible).

module coupe

import math

const deg_to_rad = f64(math.pi) / 180.0

pub struct Matrix {
pub mut:
	x [4]f32 = [f32(1.0), 0.0, 0.0, 0.0]!
	y [4]f32 = [f32(0.0), 1.0, 0.0, 0.0]!
	z [4]f32 = [f32(0.0), 0.0, 1.0, 0.0]!
	w [4]f32 = [f32(0.0), 0.0, 0.0, 1.0]!
}

pub fn Matrix.identity() Matrix {
	return Matrix{}
}

pub fn Matrix.from_float(v [16]f32) Matrix {
	return Matrix{
		x: [v[0], v[1], v[2], v[3]]!
		y: [v[4], v[5], v[6], v[7]]!
		z: [v[8], v[9], v[10], v[11]]!
		w: [v[12], v[13], v[14], v[15]]!
	}
}

pub fn (m Matrix) to_float() [16]f32 {
	return [
		m.x[0], m.x[1], m.x[2], m.x[3],
		m.y[0], m.y[1], m.y[2], m.y[3],
		m.z[0], m.z[1], m.z[2], m.z[3],
		m.w[0], m.w[1], m.w[2], m.w[3],
	]!
}

pub fn Matrix.from_translation(tx f32, ty f32, tz f32) Matrix {
	return Matrix{
		x: [f32(1.0), 0.0, 0.0, 0.0]!
		y: [f32(0.0), 1.0, 0.0, 0.0]!
		z: [f32(0.0), 0.0, 1.0, 0.0]!
		w: [tx, ty, tz, 1.0]!
	}
}

pub fn Matrix.from_scale(sx f32, sy f32, sz f32) Matrix {
	return Matrix{
		x: [sx, 0.0, 0.0, 0.0]!
		y: [f32(0.0), sy, 0.0, 0.0]!
		z: [f32(0.0), 0.0, sz, 0.0]!
		w: [f32(0.0), 0.0, 0.0, 1.0]!
	}
}

pub fn Matrix.from_perspective(fovy_deg f32, aspect f32, z_near f32, z_far f32) Matrix {
	fovy_rad := f64(fovy_deg) * deg_to_rad
	f := f32(1.0 / math.tan(fovy_rad * 0.5))
	nf := f32(1.0) / (z_near - z_far)
	return Matrix{
		x: [f / aspect, 0.0, 0.0, 0.0]!
		y: [f32(0.0), f, 0.0, 0.0]!
		z: [f32(0.0), 0.0, (z_far + z_near) * nf, -1.0]!
		w: [f32(0.0), 0.0, (f32(2.0) * z_far * z_near) * nf, 0.0]!
	}
}

pub fn Matrix.from_ortho(left f32, right f32, top f32, bottom f32, z_near f32, z_far f32) Matrix {
	dx := right - left
	dy := top - bottom
	dz := z_far - z_near
	return Matrix{
		x: [f32(2.0) / dx, 0.0, 0.0, 0.0]!
		y: [f32(0.0), f32(2.0) / dy, 0.0, 0.0]!
		z: [f32(0.0), 0.0, f32(-2.0) / dz, 0.0]!
		w: [-(right + left) / dx, -(top + bottom) / dy, -(z_far + z_near) / dz, 1.0]!
	}
}

pub fn Matrix.from_rotate(angle_deg f32, axis Vec3) Matrix {
	n := axis.normalize()
	rad := f64(angle_deg) * deg_to_rad
	c := f32(math.cos(rad))
	s := f32(math.sin(rad))
	t := f32(1.0) - c
	ax := n.get_x()
	ay := n.get_y()
	az := n.get_z()
	return Matrix{
		x: [t * ax * ax + c, t * ax * ay + s * az, t * ax * az - s * ay, 0.0]!
		y: [t * ax * ay - s * az, t * ay * ay + c, t * ay * az + s * ax, 0.0]!
		z: [t * ax * az + s * ay, t * ay * az - s * ax, t * az * az + c, 0.0]!
		w: [f32(0.0), 0.0, 0.0, 1.0]!
	}
}

pub fn Matrix.from_look_at(eye Vec3, center Vec3, up Vec3) Matrix {
	z := eye.sub(center).normalize()
	x := up.cross(z).normalize()
	y := z.cross(x)
	return Matrix{
		x: [x.get_x(), y.get_x(), z.get_x(), 0.0]!
		y: [x.get_y(), y.get_y(), z.get_y(), 0.0]!
		z: [x.get_z(), y.get_z(), z.get_z(), 0.0]!
		w: [-x.dot(eye), -y.dot(eye), -z.dot(eye), 1.0]!
	}
}

pub fn (m Matrix) transform_vec4(v Vec4) Vec4 {
	vx := v.value[0]
	vy := v.value[1]
	vz := v.value[2]
	vw := v.value[3]
	return Vec4.init(
		vx * m.x[0] + vy * m.y[0] + vz * m.z[0] + vw * m.w[0],
		vx * m.x[1] + vy * m.y[1] + vz * m.z[1] + vw * m.w[1],
		vx * m.x[2] + vy * m.y[2] + vz * m.z[2] + vw * m.w[2],
		vx * m.x[3] + vy * m.y[3] + vz * m.z[3] + vw * m.w[3],
	)
}

pub fn (m Matrix) transform_vec3(v Vec3) Vec3 {
	r := m.transform_vec4(Vec4.init(v.get_x(), v.get_y(), v.get_z(), 0.0))
	return Vec3.init(r.get_x(), r.get_y(), r.get_z())
}

pub fn (m Matrix) transform_point3d(px f32, py f32, pz f32) [3]f32 {
	r := m.transform_vec4(Vec4.init(px, py, pz, 1.0))
	w := r.get_w()
	if math.abs(w) > f32(1e-12) && math.abs(w - f32(1.0)) > f32(1e-6) {
		return [r.get_x() / w, r.get_y() / w, r.get_z() / w]!
	}
	return [r.get_x(), r.get_y(), r.get_z()]!
}

fn mul_row(r [4]f32, m Matrix) [4]f32 {
	return [
		r[0] * m.x[0] + r[1] * m.y[0] + r[2] * m.z[0] + r[3] * m.w[0],
		r[0] * m.x[1] + r[1] * m.y[1] + r[2] * m.z[1] + r[3] * m.w[1],
		r[0] * m.x[2] + r[1] * m.y[2] + r[2] * m.z[2] + r[3] * m.w[2],
		r[0] * m.x[3] + r[1] * m.y[3] + r[2] * m.z[3] + r[3] * m.w[3],
	]!
}

pub fn (a Matrix) multiply(b Matrix) Matrix {
	return Matrix{
		x: mul_row(a.x, b)
		y: mul_row(a.y, b)
		z: mul_row(a.z, b)
		w: mul_row(a.w, b)
	}
}

pub fn (m Matrix) transpose() Matrix {
	return Matrix{
		x: [m.x[0], m.y[0], m.z[0], m.w[0]]!
		y: [m.x[1], m.y[1], m.z[1], m.w[1]]!
		z: [m.x[2], m.y[2], m.z[2], m.w[2]]!
		w: [m.x[3], m.y[3], m.z[3], m.w[3]]!
	}
}

pub fn (a Matrix) near(b Matrix, eps f32) bool {
	for i in 0 .. 4 {
		if math.abs(a.x[i] - b.x[i]) > eps {
			return false
		}
		if math.abs(a.y[i] - b.y[i]) > eps {
			return false
		}
		if math.abs(a.z[i] - b.z[i]) > eps {
			return false
		}
		if math.abs(a.w[i] - b.w[i]) > eps {
			return false
		}
	}
	return true
}

pub fn (m Matrix) is_identity() bool {
	return m.near(Matrix.identity(), f32(1e-5))
}

pub fn (mat Matrix) inverse() ?Matrix {
	m := mat.to_float()
	mut inv := [16]f32{}

	inv[0] = m[5] * m[10] * m[15] - m[5] * m[11] * m[14] - m[9] * m[6] * m[15] +
		m[9] * m[7] * m[14] + m[13] * m[6] * m[11] - m[13] * m[7] * m[10]
	inv[4] = -m[4] * m[10] * m[15] + m[4] * m[11] * m[14] + m[8] * m[6] * m[15] -
		m[8] * m[7] * m[14] - m[12] * m[6] * m[11] + m[12] * m[7] * m[10]
	inv[8] = m[4] * m[9] * m[15] - m[4] * m[11] * m[13] - m[8] * m[5] * m[15] +
		m[8] * m[7] * m[13] + m[12] * m[5] * m[11] - m[12] * m[7] * m[9]
	inv[12] = -m[4] * m[9] * m[14] + m[4] * m[10] * m[13] + m[8] * m[5] * m[14] -
		m[8] * m[6] * m[13] - m[12] * m[5] * m[10] + m[12] * m[6] * m[9]

	inv[1] = -m[1] * m[10] * m[15] + m[1] * m[11] * m[14] + m[9] * m[2] * m[15] -
		m[9] * m[3] * m[14] - m[13] * m[2] * m[11] + m[13] * m[3] * m[10]
	inv[5] = m[0] * m[10] * m[15] - m[0] * m[11] * m[14] - m[8] * m[2] * m[15] +
		m[8] * m[3] * m[14] + m[12] * m[2] * m[11] - m[12] * m[3] * m[10]
	inv[9] = -m[0] * m[9] * m[15] + m[0] * m[11] * m[13] + m[8] * m[1] * m[15] -
		m[8] * m[3] * m[13] - m[12] * m[1] * m[11] + m[12] * m[3] * m[9]
	inv[13] = m[0] * m[9] * m[14] - m[0] * m[10] * m[13] - m[8] * m[1] * m[14] +
		m[8] * m[2] * m[13] + m[12] * m[1] * m[10] - m[12] * m[2] * m[9]

	inv[2] = m[1] * m[6] * m[15] - m[1] * m[7] * m[14] - m[5] * m[2] * m[15] +
		m[5] * m[3] * m[14] + m[13] * m[2] * m[7] - m[13] * m[3] * m[6]
	inv[6] = -m[0] * m[6] * m[15] + m[0] * m[7] * m[14] + m[4] * m[2] * m[15] -
		m[4] * m[3] * m[14] - m[12] * m[2] * m[7] + m[12] * m[3] * m[6]
	inv[10] = m[0] * m[5] * m[15] - m[0] * m[7] * m[13] - m[4] * m[1] * m[15] +
		m[4] * m[3] * m[13] + m[12] * m[1] * m[7] - m[12] * m[3] * m[5]
	inv[14] = -m[0] * m[5] * m[14] + m[0] * m[6] * m[13] + m[4] * m[1] * m[14] -
		m[4] * m[2] * m[13] - m[12] * m[1] * m[6] + m[12] * m[2] * m[5]

	inv[3] = -m[1] * m[6] * m[11] + m[1] * m[7] * m[10] + m[5] * m[2] * m[11] -
		m[5] * m[3] * m[10] - m[9] * m[2] * m[7] + m[9] * m[3] * m[6]
	inv[7] = m[0] * m[6] * m[11] - m[0] * m[7] * m[10] - m[4] * m[2] * m[11] +
		m[4] * m[3] * m[10] + m[8] * m[2] * m[7] - m[8] * m[3] * m[6]
	inv[11] = -m[0] * m[5] * m[11] + m[0] * m[7] * m[9] + m[4] * m[1] * m[11] -
		m[4] * m[3] * m[9] - m[8] * m[1] * m[7] + m[8] * m[3] * m[5]
	inv[15] = m[0] * m[5] * m[10] - m[0] * m[6] * m[9] - m[4] * m[1] * m[10] +
		m[4] * m[2] * m[9] + m[8] * m[1] * m[6] - m[8] * m[2] * m[5]

	det := m[0] * inv[0] + m[1] * inv[4] + m[2] * inv[8] + m[3] * inv[12]
	if math.abs(det) < f32(1e-12) {
		return none
	}
	inv_det := f32(1.0) / det
	for i in 0 .. 16 {
		inv[i] *= inv_det
	}
	return Matrix.from_float(inv)
}
