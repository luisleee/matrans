#define _POSIX_C_SOURCE 200809L

#include "benchmark.h"
#include "transpose.h"
#include "transpose_ref.h"

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { MATRIX_N = 4096 };
enum { ALIGNMENT = 64 };
enum { WARMUP_RUNS = 2 };
enum { MEASURED_RUNS = 5 };

typedef struct {
    const char *name;
    transpose_fn fn;
} strategy_entry;

#ifndef TRANSPOSE_IMPL
#define TRANSPOSE_IMPL transpose_naive
#endif

#ifndef TRANSPOSE_NAME
#define TRANSPOSE_NAME "naive"
#endif

static void *allocate_matrix(size_t elements) {
    void *ptr = NULL;
    if (posix_memalign(&ptr, ALIGNMENT, elements * sizeof(float)) != 0) {
        return NULL;
    }
    return ptr;
}

static void fill_random(float *matrix, int n) {
    srand(12345);
    for (size_t i = 0; i < (size_t)n * (size_t)n; ++i) {
        matrix[i] = (float)rand() / (float)RAND_MAX;
    }
}

static void transpose_reference(float *dst, const float *src, int n) {
    transpose_reference_c(dst, src, n);
}

static int verify_transpose(const float *actual, const float *expected, int n) {
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            size_t index = (size_t)i * (size_t)n + (size_t)j;
            if (actual[index] != expected[index]) {
                fprintf(stderr, "mismatch at (%d, %d): got=%f expected=%f\n", i, j, actual[index], expected[index]);
                return 0;
            }
        }
    }
    return 1;
}

static void print_result(const char *name, benchmark_result result, double baseline_best) {
    const double speedup = baseline_best > 0.0 ? baseline_best / result.best_seconds : 0.0;
    printf("%-16s avg=%8.6f s  best=%8.6f s  bw=%8.3f GiB/s  speedup=%6.2fx\n",
           name,
           result.average_seconds,
           result.best_seconds,
           result.bandwidth_gib,
           speedup);
}

static int run_single(const char *name, transpose_fn fn, float *dst, float *ref, const float *src, int n, double baseline_best) {
    memset(dst, 0, (size_t)n * (size_t)n * sizeof(float));
    fn(dst, src, n);
    if (!verify_transpose(dst, ref, n)) {
        fprintf(stderr, "%s verification failed\n", name);
        return 1;
    }

    benchmark_result result = benchmark_transpose(fn, dst, src, n, WARMUP_RUNS, MEASURED_RUNS);
    print_result(name, result, baseline_best > 0.0 ? baseline_best : result.best_seconds);
    return 0;
}

int main(int argc, char **argv) {
    const int run_all = argc > 1 && strcmp(argv[1], "--all") == 0;
    const size_t elements = (size_t)MATRIX_N * (size_t)MATRIX_N;
    float *src = allocate_matrix(elements);
    float *dst = allocate_matrix(elements);
    float *ref = allocate_matrix(elements);
    if (src == NULL || dst == NULL || ref == NULL) {
        fprintf(stderr, "matrix allocation failed\n");
        free(src);
        free(dst);
        free(ref);
        return 1;
    }

    fill_random(src, MATRIX_N);
    transpose_reference(ref, src, MATRIX_N);

#ifndef ENABLE_ALL_STRATEGIES
    (void)run_all;
    int rc = run_single(TRANSPOSE_NAME, TRANSPOSE_IMPL, dst, ref, src, MATRIX_N, 0.0);
    free(src);
    free(dst);
    free(ref);
    return rc;
#else
    if (!run_all) {
        int rc = run_single(TRANSPOSE_NAME, TRANSPOSE_IMPL, dst, ref, src, MATRIX_N, 0.0);
        free(src);
        free(dst);
        free(ref);
        return rc;
    }

    const strategy_entry strategies[] = {
        {"naive", transpose_naive},
        {"block64", transpose_block64},
        {"simd4x4", transpose_simd4x4},
        {"avx8x8", transpose_avx8x8},
        {"avx_block_pf", transpose_avx_block_pf},
    };

    benchmark_result baseline = benchmark_transpose(transpose_naive, dst, src, MATRIX_N, WARMUP_RUNS, MEASURED_RUNS);
    memset(dst, 0, elements * sizeof(float));
    transpose_naive(dst, src, MATRIX_N);
    if (!verify_transpose(dst, ref, MATRIX_N)) {
        fprintf(stderr, "naive verification failed\n");
        free(src);
        free(dst);
        free(ref);
        return 1;
    }

    print_result("naive", baseline, baseline.best_seconds);
    for (size_t i = 1; i < sizeof(strategies) / sizeof(strategies[0]); ++i) {
        if (run_single(strategies[i].name, strategies[i].fn, dst, ref, src, MATRIX_N, baseline.best_seconds) != 0) {
            free(src);
            free(dst);
            free(ref);
            return 1;
        }
    }

    free(src);
    free(dst);
    free(ref);
    return 0;
#endif
}
