/* SPDX-License-Identifier: Apache-2.0
 * Copyright (c) 2026 buntatoes
 *
 * C-ABI parity test verifying libgraphene-1.0 exports from Coupe V prototype.
 */
#include <assert.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include "graphene-1.0/graphene.h"

static int near_f(float a, float b, float eps) {
    return fabsf(a - b) <= eps;
}

int main(void) {
    /* Vec2 */
    graphene_vec2_t v2;
    assert(graphene_vec2_init(&v2, 3.0f, 4.0f) == &v2);
    assert(near_f(graphene_vec2_get_x(&v2), 3.0f, 1e-6f));
    assert(near_f(graphene_vec2_get_y(&v2), 4.0f, 1e-6f));

    /* Vec3 alloc/free + alignment + ops */
    graphene_vec3_t *va = graphene_vec3_alloc();
    assert(va != NULL);
    assert(((uintptr_t)va & 15u) == 0u);
    graphene_vec3_init(va, 3.0f, 4.0f, 0.0f);
    assert(near_f(graphene_vec3_get_x(va), 3.0f, 1e-6f));
    assert(near_f(graphene_vec3_get_y(va), 4.0f, 1e-6f));
    assert(near_f(graphene_vec3_get_z(va), 0.0f, 1e-6f));

    graphene_vec3_t vn;
    graphene_vec3_normalize(va, &vn);
    assert(near_f(graphene_vec3_get_x(&vn), 0.6f, 1e-5f));
    assert(near_f(graphene_vec3_get_y(&vn), 0.8f, 1e-5f));

    graphene_vec3_t cross;
    graphene_vec3_cross(graphene_vec3_x_axis(), graphene_vec3_y_axis(), &cross);
    assert(near_f(graphene_vec3_dot(&cross, graphene_vec3_z_axis()), 1.0f, 1e-6f));
    graphene_vec3_free(va);
    graphene_vec3_free(NULL);

    /* Vec4 */
    graphene_vec4_t v4;
    graphene_vec4_init(&v4, 1.0f, 2.0f, 3.0f, 4.0f);
    assert(near_f(graphene_vec4_get_x(&v4), 1.0f, 1e-6f));
    assert(near_f(graphene_vec4_get_y(&v4), 2.0f, 1e-6f));
    assert(near_f(graphene_vec4_get_z(&v4), 3.0f, 1e-6f));
    assert(near_f(graphene_vec4_get_w(&v4), 4.0f, 1e-6f));

    /* Matrix */
    graphene_matrix_t *m = graphene_matrix_alloc();
    assert(m != NULL);
    assert(((uintptr_t)m & 15u) == 0u);
    graphene_matrix_init_identity(m);
    assert(graphene_matrix_is_identity(m));

    graphene_point3d_t tr = { 3.0f, -5.0f, 7.0f };
    graphene_matrix_translate(m, &tr);
    graphene_matrix_scale(m, 2.0f, 4.0f, 0.5f);

    graphene_matrix_t inv, prod;
    assert(graphene_matrix_inverse(m, &inv));
    graphene_matrix_multiply(m, &inv, &prod);
    assert(graphene_matrix_is_identity(&prod));

    float raw[16];
    graphene_matrix_to_float(m, raw);
    graphene_matrix_t m2;
    graphene_matrix_init_from_float(&m2, raw);

    graphene_matrix_t t;
    graphene_matrix_init_translate(&t, &tr);
    graphene_point3d_t p = { 1.0f, 2.0f, 3.0f }, pout;
    graphene_matrix_transform_point3d(&t, &p, &pout);
    assert(near_f(pout.x, 4.0f, 1e-5f));
    assert(near_f(pout.y, -3.0f, 1e-5f));
    assert(near_f(pout.z, 10.0f, 1e-5f));

    graphene_matrix_t rot, persp, ortho, look, trans;
    graphene_matrix_init_rotate(&rot, 90.0f, graphene_vec3_z_axis());
    graphene_matrix_rotate(&rot, -90.0f, graphene_vec3_z_axis());
    assert(graphene_matrix_is_identity(&rot));

    graphene_matrix_init_perspective(&persp, 60.0f, 16.0f / 9.0f, 0.1f, 100.0f);
    graphene_matrix_init_ortho(&ortho, -1.0f, 1.0f, 1.0f, -1.0f, 0.1f, 10.0f);
    graphene_vec3_t eye, center;
    graphene_vec3_init(&eye, 0.0f, 0.0f, 5.0f);
    graphene_vec3_init(&center, 0.0f, 0.0f, 0.0f);
    graphene_matrix_init_look_at(&look, &eye, &center, graphene_vec3_y_axis());
    graphene_matrix_transpose(&look, &trans);
    graphene_vec3_t tv3;
    graphene_matrix_transform_vec3(&t, graphene_vec3_x_axis(), &tv3);
    assert(near_f(graphene_vec3_get_x(&tv3), 1.0f, 1e-6f));
    graphene_vec4_t tv4;
    graphene_matrix_transform_vec4(&t, &v4, &tv4);
    graphene_matrix_free(m);
    graphene_matrix_free(NULL);

    /* Point3D, Plane, Ray, Quaternion */
    graphene_point3d_t a, b, c, scaled;
    graphene_point3d_init(&a, 0.0f, 0.0f, 0.0f);
    graphene_point3d_init(&b, 1.0f, 0.0f, 0.0f);
    graphene_point3d_init(&c, 0.0f, 1.0f, 0.0f);
    graphene_point3d_scale(&b, 2.5f, &scaled);
    assert(near_f(scaled.x, 2.5f, 1e-6f));

    graphene_plane_t plane;
    graphene_plane_init_from_points(&plane, &a, &b, &c);
    graphene_vec3_t rorig, rdir;
    graphene_vec3_init(&rorig, 2.0f, 3.0f, 10.0f);
    graphene_vec3_init(&rdir, 0.0f, 0.0f, -1.0f);
    graphene_ray_t ray;
    graphene_ray_init_from_vec3(&ray, &rorig, &rdir);
    float dist = graphene_ray_get_distance_to_plane(&ray, &plane);
    assert(near_f(dist, 10.0f, 1e-5f));
    graphene_point3d_t hit;
    graphene_ray_get_position_at(&ray, dist, &hit);
    assert(near_f(hit.x, 2.0f, 1e-5f));
    assert(near_f(hit.y, 3.0f, 1e-5f));
    assert(near_f(hit.z, 0.0f, 1e-5f));

    graphene_quaternion_t q;
    graphene_quaternion_init_identity(&q);
    graphene_matrix_t qm;
    graphene_quaternion_to_matrix(&q, &qm);
    assert(graphene_matrix_is_identity(&qm));

    puts("coupe C-ABI parity OK");
    return 0;
}
