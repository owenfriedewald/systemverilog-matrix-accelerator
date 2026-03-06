# SystemVerilog Matrix Multiply Accelerator with C++ Driver

A small host-controlled accelerator prototype that computes matrix multiplication in SystemVerilog and demonstrates software orchestration with a C++ driver model.

This is an AI-relevant compute primitive: matrix multiplication is a core building block for neural network workloads.

## Why This Project
- Shows a realistic hardware/software boundary at internship-project scale
- Uses clean, parameterized RTL for a MAC-based accelerator core
- Demonstrates host-style control flow (`load -> start -> poll done -> readback`)

## Repository Layout
- `rtl/`
  - `mac_pipe.sv`
  - `matrix_mul_accel.sv`
- `tb/`
  - `tb_matrix_mul_accel.sv`
- `sw/`
  - `driver.cpp`
- `sim/`
  - `run_sim.sh`
- `docs/`
  - `architecture.md`
  - `VERIFICATION.md`

## Architecture Overview
- Accelerator top (`matrix_mul_accel`):
  - `N x N` pipelined MAC array
  - FSM controller: `S_IDLE`, `S_LOAD`, `S_COMPUTE`, `S_DONE`
  - Signed arithmetic accumulation for `C = A x B`
- MAC block (`mac_pipe`):
  - One pipeline stage
  - Computes `acc_o = acc_i + a_i * b_i`

## Host-Controlled Interface (Conceptual)
This repo uses a lightweight register-interface model in software (not a full bus protocol):
- `START` register: launch computation
- `STATUS.DONE` bit: completion status
- Matrix input load and output readback modeled as driver-side API calls

This keeps the project honest and focused while still showing how software would manage accelerator execution.

## Module Descriptions
- `rtl/mac_pipe.sv`: pipelined multiply-accumulate unit
- `rtl/matrix_mul_accel.sv`: matrix multiply accelerator core with FSM
- `tb/tb_matrix_mul_accel.sv`: directed self-checking SV testbench, includes VCD dump
- `sw/driver.cpp`: C++ host driver model with polling flow and PASS/FAIL check

## How to Simulate (SystemVerilog)
Prereq: Icarus Verilog (`iverilog`, `vvp`)

```bash
./sim/run_sim.sh
```

Expected output includes:
- `C = [[19, 22], [43, 50]]`
- `PASS`

Waveform dump:
- `build/tb_matrix_mul_accel.vcd`

## How to Run C++ Driver
Prereq: C++17 compiler (e.g., `g++` or `clang++`)

```bash
g++ -std=c++17 -O2 -Wall -Wextra -o build/driver sw/driver.cpp
./build/driver
```

Expected output ends with:
- `PASS`

## Limitations / Simplifications
- No real SoC bus implementation (AXI/APB) in RTL
- C++ driver uses a conceptual device/register model, not RTL co-simulation
- Single operation style: matrix multiply only
- Verification is lightweight directed testing (no UVM)

## Framing
This project is best described as a **host-controlled accelerator prototype** implementing an **AI-relevant compute primitive**. It is intentionally modest and focused on clean RTL + software control flow.
