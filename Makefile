PROJECT := matrans
SRC_DIR := src
ASM_DIR := asm
BUILD_DIR := build
TOOLS_DIR := tools

CC := gcc
CFLAGS := -O3 -Wall -Wextra -std=c11 -mavx2 -I$(SRC_DIR)
ASFLAGS := -O3 -mavx2
LDFLAGS :=

COMMON_SRCS := $(SRC_DIR)/main.c $(SRC_DIR)/benchmark.c $(SRC_DIR)/transpose_ref.c $(SRC_DIR)/transpose_kernels.c
NAIVE_ASM := $(ASM_DIR)/transpose_naive.S
BLOCK64_ASM := $(ASM_DIR)/transpose_block64.S
SIMD4X4_ASM := $(ASM_DIR)/transpose_simd4x4.S $(ASM_DIR)/transpose_naive.S
AVX8X8_ASM := $(ASM_DIR)/transpose_avx8x8.S $(ASM_DIR)/transpose_naive.S
AVX_BLOCK_PF_ASM := $(ASM_DIR)/transpose_avx_block_pf.S $(ASM_DIR)/transpose_naive.S
COMMON_ASM := $(ASM_DIR)/transpose_naive.S $(ASM_DIR)/transpose_block64.S $(ASM_DIR)/transpose_simd4x4.S $(ASM_DIR)/transpose_avx8x8.S $(ASM_DIR)/transpose_avx_block_pf.S

STRATEGIES := naive block64 simd4x4 avx8x8 avx_block_pf
TARGETS := $(addprefix $(BUILD_DIR)/transpose_,$(STRATEGIES)) $(BUILD_DIR)/transpose_all

.PHONY: all naive block64 simd4x4 avx8x8 avx_block_pf run bench perf clean

all: $(TARGETS)

naive: $(BUILD_DIR)/transpose_naive
block64: $(BUILD_DIR)/transpose_block64
simd4x4: $(BUILD_DIR)/transpose_simd4x4
avx8x8: $(BUILD_DIR)/transpose_avx8x8
avx_block_pf: $(BUILD_DIR)/transpose_avx_block_pf

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/transpose_naive: $(COMMON_SRCS) $(NAIVE_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_naive -DTRANSPOSE_NAME='"naive"' $(COMMON_SRCS) $(NAIVE_ASM) $(LDFLAGS) -o $@

$(BUILD_DIR)/transpose_block64: $(COMMON_SRCS) $(BLOCK64_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_block64 -DTRANSPOSE_NAME='"block64"' $(COMMON_SRCS) $(BLOCK64_ASM) $(LDFLAGS) -o $@

$(BUILD_DIR)/transpose_simd4x4: $(COMMON_SRCS) $(SIMD4X4_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_simd4x4 -DTRANSPOSE_NAME='"simd4x4"' $(COMMON_SRCS) $(SIMD4X4_ASM) $(LDFLAGS) -o $@

$(BUILD_DIR)/transpose_avx8x8: $(COMMON_SRCS) $(AVX8X8_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_avx8x8 -DTRANSPOSE_NAME='"avx8x8"' $(COMMON_SRCS) $(AVX8X8_ASM) $(LDFLAGS) -o $@

$(BUILD_DIR)/transpose_avx_block_pf: $(COMMON_SRCS) $(AVX_BLOCK_PF_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_avx_block_pf -DTRANSPOSE_NAME='"avx_block_pf"' $(COMMON_SRCS) $(AVX_BLOCK_PF_ASM) $(LDFLAGS) -o $@

$(BUILD_DIR)/transpose_all: $(COMMON_SRCS) $(COMMON_ASM) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -DTRANSPOSE_IMPL=transpose_naive -DTRANSPOSE_NAME='"all"' -DENABLE_ALL_STRATEGIES=1 $(COMMON_SRCS) $(COMMON_ASM) $(LDFLAGS) -o $@

run: $(BUILD_DIR)/transpose_$(STRATEGY)
	./$(BUILD_DIR)/transpose_$(STRATEGY)

bench: $(BUILD_DIR)/transpose_all
	./$(BUILD_DIR)/transpose_all --all

perf: $(BUILD_DIR)/transpose_$(STRATEGY)
	bash $(TOOLS_DIR)/profile.sh ./$(BUILD_DIR)/transpose_$(STRATEGY)

clean:
	rm -rf $(BUILD_DIR)
