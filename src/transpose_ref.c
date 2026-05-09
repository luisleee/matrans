#include <stddef.h>

#include "transpose_ref.h"

void transpose_reference_c(float *dst, const float *src, int n) {
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            dst[(size_t)j * (size_t)n + (size_t)i] = src[(size_t)i * (size_t)n + (size_t)j];
        }
    }
}
