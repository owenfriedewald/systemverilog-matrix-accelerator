#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"

mkdir -p "$BUILD_DIR"

echo "[sim] Compiling directed testbench..."
iverilog -g2012 -Wall \
  -o "$BUILD_DIR/simv_directed" \
  "$ROOT_DIR/rtl/mac_pipe.sv" \
  "$ROOT_DIR/rtl/matrix_mul_accel.sv" \
  "$ROOT_DIR/tb/tb_matrix_mul_accel.sv"

echo "[sim] Running simulation..."
vvp "$BUILD_DIR/simv_directed"

echo "[sim] Done."
