# SystemVerilog Matrix Multiply Accelerator

Parameterizable matrix-multiply accelerator written in SystemVerilog with a pipelined MAC array and FSM controller.

## Project Structure
- `rtl/` - synthesizable RTL
- `tb/` - self-checking testbenches
- `docs/` - verification notes and design documentation
- `build/` - local simulation binaries (ignored by git)

## Design Overview
- Compute: `C = A x B` for `N x N` signed matrices.
- Datapath: `N x N` parallel MAC units, each one pipeline stage.
- Control FSM:
  - `S_IDLE`: wait for `start`
  - `S_LOAD`: latch `A` and `B`, clear accumulators
  - `S_COMPUTE`: issue/retire `k` iterations
  - `S_DONE`: hold `done` high until `start` is low

## Key Files
- `rtl/mac_pipe.sv` - pipelined signed MAC
- `rtl/matrix_mul_accel.sv` - top-level accelerator + FSM
- `tb/tb_matrix_mul_accel.sv` - directed 2x2 test
- `tb/tb_matrix_mul_accel_rand.sv` - randomized 3x3 test (10 trials)
- `docs/VERIFICATION.md` - timestamped simulation evidence

## Interface Summary
Top module: `matrix_mul_accel #(N, DATA_W, ACC_W)`

Inputs:
- `clk`, `rst_n`, `start`
- `a_mat_i[N][N]`, `b_mat_i[N][N]`

Outputs:
- `busy`, `done`
- `c_mat_o[N][N]`

## Run Simulation
Directed test:
```bash
iverilog -g2012 -Wall -o build/simv_directed rtl/mac_pipe.sv rtl/matrix_mul_accel.sv tb/tb_matrix_mul_accel.sv
vvp build/simv_directed
```

Randomized test:
```bash
iverilog -g2012 -Wall -o build/simv_rand rtl/mac_pipe.sv rtl/matrix_mul_accel.sv tb/tb_matrix_mul_accel_rand.sv
vvp build/simv_rand
```

Expected pass strings:
- Directed: `PASS`
- Randomized: `RANDOM_PASS trials=10`
