# Work log

## Day 1
- Did: learned registers, carries and pipelining; built a 48-bit, 3-stage pipelined adder. All 8 smoke tests pass, latency 3 cycles.
- Broke: (1) q3 showed ZZ in the register exercise. (2) The adder simulation showed Z on every input and X everywhere else.
- Fixed: (1) q3 was not connected in the dut line and had no assignment. (2) The design was set as simulation top instead of the testbench, so nothing drove the clock or inputs.
