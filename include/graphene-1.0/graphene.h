/* SPDX-License-Identifier: Apache-2.0
 * Copyright (c) 2026 buntatoes
 *
 * Coupe drop-in C header compatible with graphene-1.0.
 */
#ifndef COUPE_GRAPHENE_H
#define COUPE_GRAPHENE_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec2_t;
typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec3_t;
typedef struct __attribute__((aligned(16))) { float v[4]; } graphene_vec4_t;
typedef struct __attribute__((aligned(16))) { float m[16]; } graphene_matrix_t;
typedef struct { float x, y; } graphene_point_t;
typedef struct { float x, y, z; } graphene_point3d_t;
typedef struct { float width, height; } graphene_size_t;
typedef struct { graphene_point_t origin; graphene_size_t size; } graphene_rect_t;
typedef struct { float x, y, z, w; } graphene_quaternion_t;

graphene_vec3_t *graphene_vec3_alloc(void);
void graphene_vec3_free(graphene_vec3_t *v);
graphene_vec3_t *graphene_vec3_init(graphene_vec3_t *v, float x, float y, float z);
float graphene_vec3_get_x(const graphene_vec3_t *v);
float graphene_vec3_get_y(const graphene_vec3_t *v);
float graphene_vec3_get_z(const graphene_vec3_t *v);
float graphene_vec3_dot(const graphene_vec3_t *a, const graphene_vec3_t *b);
void graphene_vec3_cross(const graphene_vec3_t *a, const graphene_vec3_t *b, graphene_vec3_t *res);
void graphene_vec3_normalize(const graphene_vec3_t *v, graphene_vec3_t *res);

graphene_vec4_t *graphene_vec4_init(graphene_vec4_t *v, float x, float y, float z, float w);

graphene_matrix_t *graphene_matrix_alloc(void);
void graphene_matrix_free(graphene_matrix_t *m);
graphene_matrix_t *graphene_matrix_init_identity(graphene_matrix_t *m);
graphene_matrix_t *graphene_matrix_init_from_float(graphene_matrix_t *m, const float v[16]);
void graphene_matrix_to_float(const graphene_matrix_t *m, float out[16]);
graphene_matrix_t *graphene_matrix_init_translate(graphene_matrix_t *m, const graphene_point3d_t *p);
graphene_matrix_t *graphene_matrix_init_scale(graphene_matrix_t *m, float sx, float sy, float sz);
graphene_matrix_t *graphene_matrix_init_perspective(graphene_matrix_t *m, float fovy, float aspect, float z_near, float z_far);
graphene_matrix_t *graphene_matrix_init_ortho(graphene_matrix_t *m, float left, float right, float top, float bottom, float z_near, float z_far);
graphene_matrix_t *graphene_matrix_init_rotate(graphene_matrix_t *m, float angle, const graphene_vec3_t *axis);
void graphene_matrix_multiply(const graphene_matrix_t *a, const graphene_matrix_t *b, graphene_matrix_t *res);
void graphene_matrix_transpose(const graphene_matrix_t *m, graphene_matrix_t *res);
bool graphene_matrix_inverse(const graphene_matrix_t *m, graphene_matrix_t *res);
void graphene_matrix_transform_vec4(const graphene_matrix_t *m, const graphene_vec4_t *v, graphene_vec4_t *res);
bool graphene_matrix_is_identity(const graphene_matrix_t *m);

graphene_point3d_t *graphene_point3d_init(graphene_point3d_t *p, float x, float y, float z);
graphene_quaternion_t *graphene_quaternion_init_identity(graphene_quaternion_t *q);
void graphene_quaternion_to_matrix(const graphene_quaternion_t *q, graphene_matrix_t *m);

#ifdef __cplusplus
}
#endif

#endif /* COUPE_GRAPHENE_H */
