/* SPDX-License-Identifier: Apache-2.0
 * Copyright (c) 2026 buntatoes
 *
 * C ABI struct layouts with 16-byte SIMD alignment matching graphene-1.0.
 */
#ifndef COUPE_ABI_TYPES_H
#define COUPE_ABI_TYPES_H

typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec2_t;
typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec3_t;
typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec4_t;
typedef struct __attribute__((aligned(16))) { float m[16]; } graphene_matrix_t;
typedef struct { float x, y, z; } graphene_point3d_t;
typedef struct { float x, y, z, w; } graphene_quaternion_t;
typedef struct { graphene_vec3_t normal; float constant; } graphene_plane_t;
typedef struct { graphene_vec3_t origin; graphene_vec3_t direction; } graphene_ray_t;

#endif /* COUPE_ABI_TYPES_H */
