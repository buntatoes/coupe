// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 buntatoes
//
// Coupe: 2D/3D/4D vector primitives in V.

module coupe

import math

pub struct Vec2 {
pub mut:
	value [4]f32
}

pub fn Vec2.init(x f32, y f32) Vec2 {
	return Vec2{
		value: [x, y, f32(0.0), f32(0.0)]!
	}
}

pub fn Vec2.zero() Vec2 {
	return Vec2{}
}

pub fn Vec2.one() Vec2 {
	return Vec2{
		value: [f32(1.0), f32(1.0), f32(0.0), f32(0.0)]!
	}
}

@[inline]
pub fn (v Vec2) get_x() f32 {
	return v.value[0]
}

@[inline]
pub fn (v Vec2) get_y() f32 {
	return v.value[1]
}

pub fn (a Vec2) add(b Vec2) Vec2 {
	return Vec2.init(a.value[0] + b.value[0], a.value[1] + b.value[1])
}

pub fn (a Vec2) sub(b Vec2) Vec2 {
	return Vec2.init(a.value[0] - b.value[0], a.value[1] - b.value[1])
}

pub fn (a Vec2) mul(b Vec2) Vec2 {
	return Vec2.init(a.value[0] * b.value[0], a.value[1] * b.value[1])
}

pub fn (v Vec2) scale(factor f32) Vec2 {
	return Vec2.init(v.value[0] * factor, v.value[1] * factor)
}

pub fn (a Vec2) dot(b Vec2) f32 {
	return a.value[0] * b.value[0] + a.value[1] * b.value[1]
}

pub fn (v Vec2) length() f32 {
	return math.sqrtf(v.dot(v))
}

pub fn (v Vec2) normalize() Vec2 {
	len := v.length()
	if len == 0.0 {
		return Vec2.zero()
	}
	return v.scale(f32(1.0) / len)
}

pub fn (a Vec2) near(b Vec2, eps f32) bool {
	return math.abs(a.value[0] - b.value[0]) <= eps && math.abs(a.value[1] - b.value[1]) <= eps
}

pub struct Vec3 {
pub mut:
	value [4]f32
}

pub fn Vec3.init(x f32, y f32, z f32) Vec3 {
	return Vec3{
		value: [x, y, z, f32(0.0)]!
	}
}

pub fn Vec3.zero() Vec3 {
	return Vec3{}
}

pub fn Vec3.one() Vec3 {
	return Vec3{
		value: [f32(1.0), f32(1.0), f32(1.0), f32(0.0)]!
	}
}

@[inline]
pub fn (v Vec3) get_x() f32 {
	return v.value[0]
}

@[inline]
pub fn (v Vec3) get_y() f32 {
	return v.value[1]
}

@[inline]
pub fn (v Vec3) get_z() f32 {
	return v.value[2]
}

pub fn (a Vec3) add(b Vec3) Vec3 {
	return Vec3.init(a.value[0] + b.value[0], a.value[1] + b.value[1], a.value[2] + b.value[2])
}

pub fn (a Vec3) sub(b Vec3) Vec3 {
	return Vec3.init(a.value[0] - b.value[0], a.value[1] - b.value[1], a.value[2] - b.value[2])
}

pub fn (a Vec3) mul(b Vec3) Vec3 {
	return Vec3.init(a.value[0] * b.value[0], a.value[1] * b.value[1], a.value[2] * b.value[2])
}

pub fn (v Vec3) scale(factor f32) Vec3 {
	return Vec3.init(v.value[0] * factor, v.value[1] * factor, v.value[2] * factor)
}

pub fn (a Vec3) dot(b Vec3) f32 {
	return a.value[0] * b.value[0] + a.value[1] * b.value[1] + a.value[2] * b.value[2]
}

pub fn (a Vec3) cross(b Vec3) Vec3 {
	ax := a.value[0]
	ay := a.value[1]
	az := a.value[2]
	bx := b.value[0]
	by := b.value[1]
	bz := b.value[2]
	return Vec3.init(ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx)
}

pub fn (v Vec3) length() f32 {
	return math.sqrtf(v.dot(v))
}

pub fn (v Vec3) normalize() Vec3 {
	len := v.length()
	if len == 0.0 {
		return Vec3.zero()
	}
	return v.scale(f32(1.0) / len)
}

pub fn (a Vec3) near(b Vec3, eps f32) bool {
	return math.abs(a.value[0] - b.value[0]) <= eps
		&& math.abs(a.value[1] - b.value[1]) <= eps
		&& math.abs(a.value[2] - b.value[2]) <= eps
}

pub struct Vec4 {
pub mut:
	value [4]f32
}

pub fn Vec4.init(x f32, y f32, z f32, w f32) Vec4 {
	return Vec4{
		value: [x, y, z, w]!
	}
}

pub fn Vec4.zero() Vec4 {
	return Vec4{}
}

pub fn Vec4.one() Vec4 {
	return Vec4{
		value: [f32(1.0), f32(1.0), f32(1.0), f32(1.0)]!
	}
}

@[inline]
pub fn (v Vec4) get_x() f32 {
	return v.value[0]
}

@[inline]
pub fn (v Vec4) get_y() f32 {
	return v.value[1]
}

@[inline]
pub fn (v Vec4) get_z() f32 {
	return v.value[2]
}

@[inline]
pub fn (v Vec4) get_w() f32 {
	return v.value[3]
}

pub fn (a Vec4) add(b Vec4) Vec4 {
	return Vec4.init(a.value[0] + b.value[0], a.value[1] + b.value[1], a.value[2] + b.value[2],
		a.value[3] + b.value[3])
}

pub fn (a Vec4) sub(b Vec4) Vec4 {
	return Vec4.init(a.value[0] - b.value[0], a.value[1] - b.value[1], a.value[2] - b.value[2],
		a.value[3] - b.value[3])
}

pub fn (a Vec4) mul(b Vec4) Vec4 {
	return Vec4.init(a.value[0] * b.value[0], a.value[1] * b.value[1], a.value[2] * b.value[2],
		a.value[3] * b.value[3])
}

pub fn (v Vec4) scale(factor f32) Vec4 {
	return Vec4.init(v.value[0] * factor, v.value[1] * factor, v.value[2] * factor, v.value[3] * factor)
}

pub fn (a Vec4) dot(b Vec4) f32 {
	return a.value[0] * b.value[0] + a.value[1] * b.value[1] + a.value[2] * b.value[2] +
		a.value[3] * b.value[3]
}

pub fn (v Vec4) length() f32 {
	return math.sqrtf(v.dot(v))
}

pub fn (v Vec4) normalize() Vec4 {
	len := v.length()
	if len == 0.0 {
		return Vec4.zero()
	}
	return v.scale(f32(1.0) / len)
}

pub fn (a Vec4) near(b Vec4, eps f32) bool {
	for i in 0 .. 4 {
		if math.abs(a.value[i] - b.value[i]) > eps {
			return false
		}
	}
	return true
}
