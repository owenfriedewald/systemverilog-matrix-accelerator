# Architecture Notes

## Computation Model
For each output element:

`C[r][c] = sum over k=0..N-1 of A[r][k] * B[k][c]`

The accelerator performs one `k`-slice issue per cycle across the full `N x N` MAC array.

## Datapath
- `N x N` instantiated `mac_pipe` units.
- `a_k[r]` selects row operand `A[r][k_sel]`.
- `b_k[c]` selects column operand `B[k_sel][c]`.
- `acc_feed[r][c]` bypasses the most recent MAC output back to `acc_i` to support back-to-back pipeline issues.

## Controller
State machine:
- `S_IDLE`: waits for `start`
- `S_LOAD`: captures input matrices and clears accumulators
- `S_COMPUTE`: issues `N` MAC-valid cycles and retires `N` pipeline outputs
- `S_DONE`: indicates completion via `done`

Counters:
- `issue_cnt_q`: tracks issued `k` iterations
- `retire_cnt_q`: tracks retired pipeline results

## Handshake Behavior
- `start` should be pulsed for one cycle.
- `busy` is high during load/compute.
- `done` is high in `S_DONE` and clears after `start` is low.
