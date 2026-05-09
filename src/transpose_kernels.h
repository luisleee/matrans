#ifndef TRANSPOSE_KERNELS_H
#define TRANSPOSE_KERNELS_H

void transpose_naive_c(float *dst, const float *src, int n);
void transpose_block64_c(float *dst, const float *src, int n);
void transpose_simd4x4_c(float *dst, const float *src, int n);
void transpose_avx8x8_c(float *dst, const float *src, int n);
void transpose_avx_block_pf_c(float *dst, const float *src, int n);

#endif
