# Work log

## Day 1
- Did: learned registers, carries and pipelining; built a 48-bit, 3-stage pipelined adder. All 8 smoke tests pass, latency 3 cycles.
- Broke: (1) q3 showed ZZ in the register exercise. (2) The adder simulation showed Z on every input and X everywhere else.
- Fixed: (1) q3 was not connected in the dut line and had no assignment. (2) The design was set as simulation top instead of the testbench, so nothing drove the clock or inputs.

## Day 2
- Did: wrote a random testbench with a reference model; both adders pass 1,000 random additions. Synthesised both on xc7a100tcsg324-1 (post-synthesis estimates). Flat: 50 LUTs, 147 FFs, 305 MHz. Pipelined: 48 LUTs, 198 FFs, 426 MHz (+40%).
- Broke: (1) the testbench failed 999 of 1,000 tests although the adder was correct. (2) The first synthesis used the wrong chip (200T).
- Fixed: (1) sum was compared with the current a + b instead of the expected value delayed by the design's latency. (2) Set the part to xc7a100tcsg324-1 and re-ran.

## Day 3
- Did: learned how a fully connected layer becomes a matrix multiply, and how to count MACs (M x K x N). The 784 -> 32 -> 10 network needs 25,088 + 320 = 25,408 MACs per image. Wrote a matrix-multiply reference model in Python; it matches NumPy on 1,000 random 4x4 int8 tests (64 MACs each).
- Broke: (1) the first version used A[i, j] * B[j, i], so it multiplied the same pair every time. (2) I applied ReLU as an absolute value.
- Fixed: (1) k has to walk along the row of A and down the column of B: A[i, k] * B[k, j]. (2) ReLU turns negative numbers into 0.
