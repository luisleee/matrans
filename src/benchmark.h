#ifndef BENCHMARK_H
#define BENCHMARK_H

#include <stddef.h>

typedef void (*transpose_fn)(float *dst, const float *src, int n);

typedef struct {
    double average_seconds;
    double best_seconds;
    double bandwidth_gib;
} benchmark_result;

benchmark_result benchmark_transpose(transpose_fn fn, float *dst, const float *src, int n, int warmup_runs, int measured_runs);
double bytes_to_gib_per_second(size_t bytes, double seconds);

#endif
