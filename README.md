# matrans

单精度 `4096 x 4096` 矩阵转置性能实验项目。

主程序：
- 分配矩阵内存
- 填充随机单精度矩阵
- 调用不同的转置核心
- 校验结果正确性
- 输出时间、带宽和加速比

转置核心放在 `asm/` 目录，当前包含 5 种策略：
- `naive`：朴素逐元素转置
- `block64`：`64 x 64` 分块转置
- `simd4x4`：`4 x 4` SSE 转置
- `avx8x8`：`8 x 8` AVX2 转置
- `avx_block_pf`：AVX2 + blocking + prefetch

## 硬件依赖

目标平台：
- `x86_64`
- 支持 SSE
- 支持 AVX2

## 软件依赖

构建和运行需要：
- Linux
- `gcc`
- `make`
- `as`
- `bash`

性能分析需要：
- `perf`

其中：
- `naive` 和 `block64` 主要依赖基础 x86-64 / SSE 标量浮点访存
- `simd4x4` 需要 SSE 指令
- `avx8x8` 和 `avx_block_pf` 需要 AVX/AVX2 指令

如果机器不支持 AVX2，`avx8x8` 和 `avx_block_pf` 不能运行。

可用下面命令检查：

```bash
lscpu | grep Flags
```

输出中至少应看到：
- `sse`
- `sse2`
- `avx`
- `avx2`

## 编译选项

当前 Makefile 使用：

```make
-O3 -Wall -Wextra -std=c11 -mavx2
```

## Make 用法

### 1. 编译全部程序

```bash
make all
```

会生成：
- `build/transpose_naive`
- `build/transpose_block64`
- `build/transpose_simd4x4`
- `build/transpose_avx8x8`
- `build/transpose_avx_block_pf`
- `build/transpose_all`

### 2. 只编译某一种策略

```bash
make naive
make block64
make simd4x4
make avx8x8
make avx_block_pf
```

### 3. 运行某一种策略

```bash
make run STRATEGY=naive
make run STRATEGY=block64
make run STRATEGY=simd4x4
make run STRATEGY=avx8x8
make run STRATEGY=avx_block_pf
```

程序会输出：
- 平均耗时 `avg`
- 最优耗时 `best`
- 估算带宽 `bw`
- 相对基线的加速比 `speedup`

### 4. 统一跑全部策略基准

```bash
make bench
```

这会运行 `build/transpose_all --all`，按统一格式输出所有策略的性能对比表。

### 5. 使用 perf 做性能分析

```bash
make perf STRATEGY=naive
make perf STRATEGY=block64
make perf STRATEGY=simd4x4
make perf STRATEGY=avx8x8
make perf STRATEGY=avx_block_pf
```

实际调用的是：

```bash
bash tools/profile.sh ./build/transpose_<strategy>
```

默认统计项目：
- `cycles`
- `instructions`
- `cache-references`
- `cache-misses`
- `branches`
- `branch-misses`

### 6. 清理构建产物

```bash
make clean
```
