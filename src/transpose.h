#ifndef TRANSPOSE_H
#define TRANSPOSE_H

#ifdef __cplusplus
extern "C" {
#endif

void transpose_naive(float *dst, const float *src, int n);
void transpose_block64(float *dst, const float *src, int n);
void transpose_simd4x4(float *dst, const float *src, int n);
void transpose_avx8x8(float *dst, const float *src, int n);
void transpose_avx_block_pf(float *dst, const float *src, int n);

#ifdef __cplusplus
}
#endif

#endif
