# Matrix Multiply Accelerator Verification Log

- Date: 2026-03-06 11:44:27 CST
- Environment: macOS, Icarus Verilog 13.0
- Directory: `/Users/owenfriedewald/Documents/systemverilog`

## Design Files
- `rtl/mac_pipe.sv`: 1-stage pipelined signed MAC
- `rtl/matrix_mul_accel.sv`: parameterized `N x N` matrix multiplier with FSM controller (`S_IDLE`, `S_LOAD`, `S_COMPUTE`, `S_DONE`)
- `tb/tb_matrix_mul_accel.sv`: directed 2x2 self-checking test
- `tb/tb_matrix_mul_accel_rand.sv`: randomized 3x3 self-checking test (10 trials)

## Tool Check
Command:
```bash
iverilog -V | head -n 2
```
Observed:
```text
Icarus Verilog version 13.0 (stable) (v13_0)
```

## Directed Test
Command:
```bash
iverilog -g2012 -Wall -o build/simv_directed rtl/mac_pipe.sv rtl/matrix_mul_accel.sv tb/tb_matrix_mul_accel.sv
vvp build/simv_directed
```
Observed:
```text
C = [[19, 22], [43, 50]]
PASS
```

## Randomized Test
Command:
```bash
iverilog -g2012 -Wall -o build/simv_rand rtl/mac_pipe.sv rtl/matrix_mul_accel.sv tb/tb_matrix_mul_accel_rand.sv
vvp build/simv_rand
```
Observed:
```text
RANDOM_PASS trials=10
```

## Notes
- Datapath includes accumulator bypass (`acc_feed`) so pipelined MAC results chain correctly across `k` iterations.
- FSM protocol:
  - `start` pulse triggers load + compute
  - `busy` asserted during load/compute
  - `done` asserted in done state until `start` is deasserted
