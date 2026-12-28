# 8-bit Systolic-Array AI Accelerator

A 4x4 int8 systolic-array accelerator in Verilog, built and verified in simulation. The goal is to run a small quantized MNIST network bit-exact against a Python model.

**Status:** in progress. The pipelining study and the Python reference model are done. Next: the MAC unit.

## Progress

| Block | File | Result |
|---|---|---|
| Pipelined adder | `rtl/pipelined_adder.v` | 8 directed and 1,000 random tests pass, latency 3 cycles |
| Flat adder (baseline) | `rtl/flat_adder.v` | 1,000 random tests pass, latency 2 cycles |
| Matrix-multiply reference model | `model/matmul.py` | Matches NumPy on 1,000 random 4x4 int8 tests |
| MAC unit | | Next |
| Processing element (PE) | | Planned |
| 4x4 array | | Planned |
| MNIST demo | | Planned |

## What does a pipeline buy?

The same 48-bit adder, with and without a 3-stage pipeline:

| Design | LUTs | FFs | WNS at 2 ns | Fmax |
|---|---|---|---|---|
| `flat_adder` | 50 | 147 | -1.281 ns | 305 MHz |
| `pipelined_adder` | 48 | 198 | -0.345 ns | 426 MHz |

Splitting the carry chain into three raises Fmax by about 40% for 51 extra flip-flops and one more cycle of latency. These are post-synthesis estimates from Vivado 2025.2 (out-of-context, `xc7a100tcsg324-1`), not measurements on a board.

## Layout

- `rtl/`: Verilog design files
- `tb/`: testbenches
- `model/`: Python reference model
- `synth/`: timing constraint for Vivado
- `docs/`: work log, waveforms and schematics

## Run the tests

**Python model** (needs NumPy):

```
python model/matmul.py
```

**Verilog, with Icarus Verilog:**

```
iverilog -g2012 -o smoke.out rtl/pipelined_adder.v tb/tb_smoke.v
vvp smoke.out

iverilog -g2012 -o random.out rtl/pipelined_adder.v tb/tb_random.v
vvp random.out
```

**Verilog, with Vivado:** add the design file and one testbench, set the testbench as the simulation top, choose Run Behavioral Simulation, then type `run all` in the Tcl Console.

Each test ends with a line starting `ALL PASS`.
