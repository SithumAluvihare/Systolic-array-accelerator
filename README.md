# 8-bit Systolic-Array AI Accelerator

A 4x4 int8 systolic-array accelerator in Verilog, built and verified in simulation. The goal is to run a small quantized MNIST network bit-exact against a Python model.

**Status:** in progress. The first building block, a 3-stage pipelined adder, is done.

| Block | File | Result |
|---|---|---|
| Pipelined adder | `rtl/pipelined_adder.v` | 8/8 smoke tests pass, latency 3 cycles |

## Layout

- `rtl/`: Verilog design files
- `tb/`: testbenches
- `model/`: Python reference model (planned)
- `synth/`: Vivado scripts and reports (planned)
- `docs/`: work log and diagrams

## Run the test

**Vivado:** add `rtl/pipelined_adder.v` as a design source and `tb/tb_smoke.v` as a simulation source, set `tb_smoke` as the simulation top, then choose Run Behavioral Simulation.

**Icarus Verilog:**

```
iverilog -g2012 -o adder.out rtl/pipelined_adder.v tb/tb_smoke.v
vvp adder.out
```

Expected last result line: `ALL PASS: 8 results, latency 3 cycles`
