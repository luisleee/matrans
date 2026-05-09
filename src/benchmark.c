#define _POSIX_C_SOURCE 200809L

#include "benchmark.h"

#include <float.h>
#include <string.h>
#include <time.h>

static double elapsed_seconds(const struct timespec *start, const struct timespec *end) {
    return (double)(end->tv_sec - start->tv_sec) + (double)(end->tv_nsec - start->tv_nsec) / 1000000000.0;
}

double bytes_to_gib_per_second(size_t bytes, double seconds) {
    const double gib = 1024.0 * 1024.0 * 1024.0;
    return ((double)bytes / gib) / seconds;
}

benchmark_result benchmark_transpose(transpose_fn fn, float *dst, const float *src, int n, int warmup_runs, int measured_runs) {
    struct timespec start;
    struct timespec end;
    double total = 0.0;
    double best = DBL_MAX;
    const size_t bytes = 2ULL * (size_t)n * (size_t)n * sizeof(float);

    for (int i = 0; i < warmup_runs; ++i) {
        fn(dst, src, n);
    }

    for (int i = 0; i < measured_runs; ++i) {
        memset(dst, 0, (size_t)n * (size_t)n * sizeof(float));
        clock_gettime(CLOCK_MONOTONIC_RAW, &start);
        fn(dst, src, n);
        clock_gettime(CLOCK_MONOTONIC_RAW, &end);

        double seconds = elapsed_seconds(&start, &end);
        total += seconds;
        if (seconds < best) {
            best = seconds;
        }
    }

    benchmark_result result;
    result.average_seconds = total / (double)measured_runs;
    result.best_seconds = best;
    result.bandwidth_gib = bytes_to_gib_per_second(bytes, best);
    return result;
}
