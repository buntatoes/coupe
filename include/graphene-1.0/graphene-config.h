/* SPDX-License-Identifier: BSD-3-Clause
 * Copyright (c) 2026 buntatoes
 *
 * Coupe build configuration header (graphene-1.0 C-ABI compatibility layer).
 */
#ifndef COUPE_GRAPHENE_CONFIG_H
#define COUPE_GRAPHENE_CONFIG_H

#ifndef GRAPHENE_HAS_SCALAR
#define GRAPHENE_HAS_SCALAR 1
#endif

#if defined(__SSE2__)
#ifndef GRAPHENE_HAS_SSE
#define GRAPHENE_HAS_SSE 1
#endif
#endif

#if defined(__ARM_NEON)
#ifndef GRAPHENE_HAS_ARM_NEON
#define GRAPHENE_HAS_ARM_NEON 1
#endif
#endif

#endif /* COUPE_GRAPHENE_CONFIG_H */
