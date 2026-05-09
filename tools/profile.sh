#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "usage: $0 <binary> [args...]" >&2
    exit 1
fi

if ! command -v perf >/dev/null 2>&1; then
    echo "perf is not installed or not in PATH" >&2
    exit 127
fi

binary="$1"
shift || true

perf stat -e cycles,instructions,cache-references,cache-misses,branches,branch-misses "$binary" "$@"
