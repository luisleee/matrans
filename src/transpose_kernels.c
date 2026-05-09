#include <immintrin.h>
#include <stddef.h>

#include "transpose_kernels.h"

void transpose_naive_c(float *dst, const float *src, int n) {
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            dst[(size_t)j * (size_t)n + (size_t)i] = src[(size_t)i * (size_t)n + (size_t)j];
        }
    }
}

void transpose_block64_c(float *dst, const float *src, int n) {
    const int block = 64;
    for (int ii = 0; ii < n; ii += block) {
        for (int jj = 0; jj < n; jj += block) {
            const int i_end = ii + block < n ? ii + block : n;
            const int j_end = jj + block < n ? jj + block : n;
            for (int i = ii; i < i_end; ++i) {
                for (int j = jj; j < j_end; ++j) {
                    dst[(size_t)j * (size_t)n + (size_t)i] = src[(size_t)i * (size_t)n + (size_t)j];
                }
            }
        }
    }
}

static inline void transpose4_ps(__m128 *r0, __m128 *r1, __m128 *r2, __m128 *r3) {
    __m128 t0 = _mm_unpacklo_ps(*r0, *r1);
    __m128 t1 = _mm_unpackhi_ps(*r0, *r1);
    __m128 t2 = _mm_unpacklo_ps(*r2, *r3);
    __m128 t3 = _mm_unpackhi_ps(*r2, *r3);
    *r0 = _mm_movelh_ps(t0, t2);
    *r1 = _mm_movehl_ps(t2, t0);
    *r2 = _mm_movelh_ps(t1, t3);
    *r3 = _mm_movehl_ps(t3, t1);
}

void transpose_simd4x4_c(float *dst, const float *src, int n) {
    for (int i = 0; i < n; i += 4) {
        for (int j = 0; j < n; j += 4) {
            __m128 r0 = _mm_loadu_ps(src + (size_t)(i + 0) * (size_t)n + (size_t)j);
            __m128 r1 = _mm_loadu_ps(src + (size_t)(i + 1) * (size_t)n + (size_t)j);
            __m128 r2 = _mm_loadu_ps(src + (size_t)(i + 2) * (size_t)n + (size_t)j);
            __m128 r3 = _mm_loadu_ps(src + (size_t)(i + 3) * (size_t)n + (size_t)j);
            transpose4_ps(&r0, &r1, &r2, &r3);
            _mm_storeu_ps(dst + (size_t)(j + 0) * (size_t)n + (size_t)i, r0);
            _mm_storeu_ps(dst + (size_t)(j + 1) * (size_t)n + (size_t)i, r1);
            _mm_storeu_ps(dst + (size_t)(j + 2) * (size_t)n + (size_t)i, r2);
            _mm_storeu_ps(dst + (size_t)(j + 3) * (size_t)n + (size_t)i, r3);
        }
    }
}

static inline void transpose8_ps(__m256 *r0, __m256 *r1, __m256 *r2, __m256 *r3,
                                 __m256 *r4, __m256 *r5, __m256 *r6, __m256 *r7) {
    __m256 t0 = _mm256_unpacklo_ps(*r0, *r1);
    __m256 t1 = _mm256_unpackhi_ps(*r0, *r1);
    __m256 t2 = _mm256_unpacklo_ps(*r2, *r3);
    __m256 t3 = _mm256_unpackhi_ps(*r2, *r3);
    __m256 t4 = _mm256_unpacklo_ps(*r4, *r5);
    __m256 t5 = _mm256_unpackhi_ps(*r4, *r5);
    __m256 t6 = _mm256_unpacklo_ps(*r6, *r7);
    __m256 t7 = _mm256_unpackhi_ps(*r6, *r7);

    __m256 s0 = _mm256_shuffle_ps(t0, t2, 0x44);
    __m256 s1 = _mm256_shuffle_ps(t0, t2, 0xEE);
    __m256 s2 = _mm256_shuffle_ps(t1, t3, 0x44);
    __m256 s3 = _mm256_shuffle_ps(t1, t3, 0xEE);
    __m256 s4 = _mm256_shuffle_ps(t4, t6, 0x44);
    __m256 s5 = _mm256_shuffle_ps(t4, t6, 0xEE);
    __m256 s6 = _mm256_shuffle_ps(t5, t7, 0x44);
    __m256 s7 = _mm256_shuffle_ps(t5, t7, 0xEE);

    *r0 = _mm256_permute2f128_ps(s0, s4, 0x20);
    *r1 = _mm256_permute2f128_ps(s1, s5, 0x20);
    *r2 = _mm256_permute2f128_ps(s2, s6, 0x20);
    *r3 = _mm256_permute2f128_ps(s3, s7, 0x20);
    *r4 = _mm256_permute2f128_ps(s0, s4, 0x31);
    *r5 = _mm256_permute2f128_ps(s1, s5, 0x31);
    *r6 = _mm256_permute2f128_ps(s2, s6, 0x31);
    *r7 = _mm256_permute2f128_ps(s3, s7, 0x31);
}

void transpose_avx8x8_c(float *dst, const float *src, int n) {
    for (int i = 0; i < n; i += 8) {
        for (int j = 0; j < n; j += 8) {
            __m256 r0 = _mm256_loadu_ps(src + (size_t)(i + 0) * (size_t)n + (size_t)j);
            __m256 r1 = _mm256_loadu_ps(src + (size_t)(i + 1) * (size_t)n + (size_t)j);
            __m256 r2 = _mm256_loadu_ps(src + (size_t)(i + 2) * (size_t)n + (size_t)j);
            __m256 r3 = _mm256_loadu_ps(src + (size_t)(i + 3) * (size_t)n + (size_t)j);
            __m256 r4 = _mm256_loadu_ps(src + (size_t)(i + 4) * (size_t)n + (size_t)j);
            __m256 r5 = _mm256_loadu_ps(src + (size_t)(i + 5) * (size_t)n + (size_t)j);
            __m256 r6 = _mm256_loadu_ps(src + (size_t)(i + 6) * (size_t)n + (size_t)j);
            __m256 r7 = _mm256_loadu_ps(src + (size_t)(i + 7) * (size_t)n + (size_t)j);
            transpose8_ps(&r0, &r1, &r2, &r3, &r4, &r5, &r6, &r7);
            _mm256_storeu_ps(dst + (size_t)(j + 0) * (size_t)n + (size_t)i, r0);
            _mm256_storeu_ps(dst + (size_t)(j + 1) * (size_t)n + (size_t)i, r1);
            _mm256_storeu_ps(dst + (size_t)(j + 2) * (size_t)n + (size_t)i, r2);
            _mm256_storeu_ps(dst + (size_t)(j + 3) * (size_t)n + (size_t)i, r3);
            _mm256_storeu_ps(dst + (size_t)(j + 4) * (size_t)n + (size_t)i, r4);
            _mm256_storeu_ps(dst + (size_t)(j + 5) * (size_t)n + (size_t)i, r5);
            _mm256_storeu_ps(dst + (size_t)(j + 6) * (size_t)n + (size_t)i, r6);
            _mm256_storeu_ps(dst + (size_t)(j + 7) * (size_t)n + (size_t)i, r7);
        }
    }
    _mm256_zeroupper();
}

void transpose_avx_block_pf_c(float *dst, const float *src, int n) {
    const int block = 64;
    for (int ii = 0; ii < n; ii += block) {
        for (int jj = 0; jj < n; jj += block) {
            const int i_end = ii + block < n ? ii + block : n;
            const int j_end = jj + block < n ? jj + block : n;
            for (int i = ii; i < i_end; i += 8) {
                for (int j = jj; j < j_end; j += 8) {
                    __builtin_prefetch(src + (size_t)i * (size_t)n + (size_t)j + 64, 0, 3);
                    __builtin_prefetch(src + (size_t)(i + 4) * (size_t)n + (size_t)j + 64, 0, 3);
                    __m256 r0 = _mm256_loadu_ps(src + (size_t)(i + 0) * (size_t)n + (size_t)j);
                    __m256 r1 = _mm256_loadu_ps(src + (size_t)(i + 1) * (size_t)n + (size_t)j);
                    __m256 r2 = _mm256_loadu_ps(src + (size_t)(i + 2) * (size_t)n + (size_t)j);
                    __m256 r3 = _mm256_loadu_ps(src + (size_t)(i + 3) * (size_t)n + (size_t)j);
                    __m256 r4 = _mm256_loadu_ps(src + (size_t)(i + 4) * (size_t)n + (size_t)j);
                    __m256 r5 = _mm256_loadu_ps(src + (size_t)(i + 5) * (size_t)n + (size_t)j);
                    __m256 r6 = _mm256_loadu_ps(src + (size_t)(i + 6) * (size_t)n + (size_t)j);
                    __m256 r7 = _mm256_loadu_ps(src + (size_t)(i + 7) * (size_t)n + (size_t)j);
                    transpose8_ps(&r0, &r1, &r2, &r3, &r4, &r5, &r6, &r7);
                    _mm256_storeu_ps(dst + (size_t)(j + 0) * (size_t)n + (size_t)i, r0);
                    _mm256_storeu_ps(dst + (size_t)(j + 1) * (size_t)n + (size_t)i, r1);
                    _mm256_storeu_ps(dst + (size_t)(j + 2) * (size_t)n + (size_t)i, r2);
                    _mm256_storeu_ps(dst + (size_t)(j + 3) * (size_t)n + (size_t)i, r3);
                    _mm256_storeu_ps(dst + (size_t)(j + 4) * (size_t)n + (size_t)i, r4);
                    _mm256_storeu_ps(dst + (size_t)(j + 5) * (size_t)n + (size_t)i, r5);
                    _mm256_storeu_ps(dst + (size_t)(j + 6) * (size_t)n + (size_t)i, r6);
                    _mm256_storeu_ps(dst + (size_t)(j + 7) * (size_t)n + (size_t)i, r7);
                }
            }
        }
    }
    _mm256_zeroupper();
}
