// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: Geometry primitives (Point, Point3D, Size, Rect, Quaternion, Box, Sphere, Plane, Ray).

module coupe

import math

pub struct Point {
pub mut:
	x f32
	y f32
}

pub fn Point.init(x f32, y f32) Point {
	return Point{
		x: x
		y: y
	}
}

pub fn (a Point) distance(b Point) f32 {
	dx := a.x - b.x
	dy := a.y - b.y
	return math.sqrtf(dx * dx + dy * dy)
}

pub struct Point3D {
pub mut:
	x f32
	y f32
	z f32
}

pub fn Point3D.init(x f32, y f32, z f32) Point3D {
	return Point3D{
		x: x
		y: y
		z: z
	}
}

pub fn (p Point3D) to_vec3() Vec3 {
	return Vec3.init(p.x, p.y, p.z)
}

pub fn (p Point3D) scale(factor f32) Point3D {
	return Point3D.init(p.x * factor, p.y * factor, p.z * factor)
}

pub struct Size {
pub mut:
	width  f32
	height f32
}

pub fn Size.init(w f32, h f32) Size {
	return Size{
		width: w
		height: h
	}
}

pub struct Rect {
pub mut:
	origin Point
	size   Size
}

pub fn Rect.init(x f32, y f32, w f32, h f32) Rect {
	return Rect{
		origin: Point.init(x, y)
		size: Size.init(w, h)
	}
}

pub fn (r Rect) contains_point(p Point) bool {
	return p.x >= r.origin.x && p.x <= r.origin.x + r.size.width && p.y >= r.origin.y
		&& p.y <= r.origin.y + r.size.height
}

pub struct Quaternion {
pub mut:
	x f32
	y f32
	z f32
	w f32 = 1.0
}

pub fn Quaternion.identity() Quaternion {
	return Quaternion{
		x: 0.0
		y: 0.0
		z: 0.0
		w: 1.0
	}
}

pub fn (q Quaternion) normalize() Quaternion {
	len := math.sqrtf(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w)
	if len == 0.0 {
		return Quaternion.identity()
	}
	return Quaternion{
		x: q.x / len
		y: q.y / len
		z: q.z / len
		w: q.w / len
	}
}

pub fn (a Quaternion) multiply(b Quaternion) Quaternion {
	return Quaternion{
		x: a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y
		y: a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x
		z: a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w
		w: a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z
	}
}

pub fn (self Quaternion) to_matrix() Matrix {
	q := self.normalize()
	xx := q.x * q.x
	yy := q.y * q.y
	zz := q.z * q.z
	xy := q.x * q.y
	xz := q.x * q.z
	yz := q.y * q.z
	wx := q.w * q.x
	wy := q.w * q.y
	wz := q.w * q.z
	return Matrix{
		x: [f32(1.0) - f32(2.0) * (yy + zz), f32(2.0) * (xy + wz), f32(2.0) * (xz - wy), 0.0]!
		y: [f32(2.0) * (xy - wz), f32(1.0) - f32(2.0) * (xx + zz), f32(2.0) * (yz + wx), 0.0]!
		z: [f32(2.0) * (xz + wy), f32(2.0) * (yz - wx), f32(1.0) - f32(2.0) * (xx + yy), 0.0]!
		w: [f32(0.0), 0.0, 0.0, 1.0]!
	}
}

pub struct Box {
pub mut:
	min Vec3
	max Vec3
}

pub fn Box.init(min_p Point3D, max_p Point3D) Box {
	return Box{
		min: min_p.to_vec3()
		max: max_p.to_vec3()
	}
}

pub struct Sphere {
pub mut:
	center Vec3
	radius f32
}

pub struct Plane {
pub mut:
	normal   Vec3 = Vec3.init(0.0, 0.0, 1.0)
	constant f32
}

pub fn Plane.from_points(a Point3D, b Point3D, c Point3D) Plane {
	va := a.to_vec3()
	ab := b.to_vec3().sub(va)
	ac := c.to_vec3().sub(va)
	n := ab.cross(ac).normalize()
	d := -n.dot(va)
	return Plane{
		normal: n
		constant: d
	}
}

pub struct Ray {
pub mut:
	origin    Vec3
	direction Vec3 = Vec3.init(0.0, 0.0, -1.0)
}

pub fn Ray.from_vec3(origin ?Vec3, direction ?Vec3) Ray {
	return Ray{
		origin: origin or { Vec3.zero() }
		direction: if d := direction { d.normalize() } else { Vec3.zero() }
	}
}

pub fn (r Ray) distance_to_plane(p Plane) f32 {
	denom := p.normal.dot(r.direction)
	if math.abs(denom) < f32(1e-12) {
		return f32(math.inf(1))
	}
	t := -(p.normal.dot(r.origin) + p.constant) / denom
	return if t >= f32(0.0) { t } else { f32(math.inf(1)) }
}

pub fn (r Ray) position_at(t f32) Point3D {
	p := r.origin.add(r.direction.scale(t))
	return Point3D.init(p.get_x(), p.get_y(), p.get_z())
}
