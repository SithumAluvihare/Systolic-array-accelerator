`timescale 1ns/1ps
`default_nettype none

// 3-stage pipelined adder (default 48-bit = 3 pieces of 16 bits)
// Latency: 3 cycles.  Throughput: 1 result per cycle.
module pipelined_adder #(
    parameter C = 16                     // bits per piece
)(
    input  wire             clk,
    input  wire             rst,         // synchronous, active-high
    input  wire             in_valid,
    input  wire [3*C-1:0]   a,
    input  wire [3*C-1:0]   b,
    output reg              out_valid,
    output reg  [3*C:0]     sum          // one extra bit for the carry out
);

    // ---------- Stage 1: add LOW ----------
    reg           v1;
    reg           c1;
    reg [C-1:0]   s1_lo;
    reg [C-1:0]   a1_mid, b1_mid;
    reg [C-1:0]   a1_hi,  b1_hi;

    always @(posedge clk) begin
        if (rst) v1 <= 1'b0;
        else     v1 <= in_valid;

        {c1, s1_lo} <= a[C-1:0] + b[C-1:0];
        a1_mid <= a[2*C-1:C];     b1_mid <= b[2*C-1:C];
        a1_hi  <= a[3*C-1:2*C];   b1_hi  <= b[3*C-1:2*C];
    end

    // ---------- Stage 2: add MID ----------
    reg           v2;
    reg           c2;
    reg [C-1:0]   s2_lo, s2_mid;
    reg [C-1:0]   a2_hi, b2_hi;

    always @(posedge clk) begin
        if (rst) v2 <= 1'b0;
        else     v2 <= v1;

        {c2, s2_mid} <= a1_mid + b1_mid + c1;
        s2_lo <= s1_lo;
        a2_hi <= a1_hi;
        b2_hi <= b1_hi;
    end

    // ---------- Stage 3: add HIGH, build the result ----------
    always @(posedge clk) begin
        if (rst) out_valid <= 1'b0;
        else     out_valid <= v2;

        sum[3*C:2*C] <= a2_hi + b2_hi + c2;
        sum[2*C-1:C] <= s2_mid;
        sum[C-1:0]   <= s2_lo;
    end

endmodule
`default_nettype wire
