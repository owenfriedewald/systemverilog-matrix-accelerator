# Architecture

## Scope
This project is a host-controlled accelerator prototype for matrix multiplication. It models a realistic hardware/software boundary without implementing a full SoC bus.

## Hardware Block
- Top module: `rtl/matrix_mul_accel.sv`
- Compute primitive: `rtl/mac_pipe.sv`
- Operation: `C = A x B` for signed `N x N` matrices

The accelerator instantiates an `N x N` grid of pipelined MAC units. Each compute cycle issues one `k` slice of the matrix multiply, and results are accumulated until all `k` iterations retire.

## FSM Control
`matrix_mul_accel` uses a 4-state FSM:
- `S_IDLE`: wait for `start`
- `S_LOAD`: latch input matrices and clear accumulators
- `S_COMPUTE`: issue and retire pipeline work
- `S_DONE`: assert completion until host clears/restarts handshake

## Host-Controlled Register Model (Conceptual)
To demonstrate software orchestration, the repo defines a lightweight register model on the software side:
- `START` register (`0x00`): write `1` to begin compute
- `STATUS` register (`0x04`): `DONE` bit indicates completion
- Matrix A/B load: modeled as host writes before `START`
- Matrix C readback: modeled as host reads after `DONE`

This is intentionally simple and not a full AXI/APB implementation.

## Software Driver Flow
`sw/driver.cpp` demonstrates expected control flow:
1. Prepare input matrices `A` and `B`
2. Compute software reference result
3. Load accelerator inputs
4. Write `START`
5. Poll `STATUS.DONE`
6. Read output matrix `C`
7. Compare against software reference and print `PASS`/`FAIL`

## Verification
- `tb/tb_matrix_mul_accel.sv`: directed self-checking testbench with VCD dump
- `sim/run_sim.sh`: one-command Icarus Verilog compile/run for directed simulation
