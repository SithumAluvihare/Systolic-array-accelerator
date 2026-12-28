`timescale 1ns/1ps
`default_nettype none

// Same 48-bit adder as pipelined_adder, but the whole addition happens in ONE
// clock cycle. Built as a baseline to measure what the pipeline gains.
// Latency: 2 cycles.  Throughput: 1 result per cycle.
module flat_adder #(
    parameter C = 16
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             in_valid,
    input  wire [3*C-1:0]   a,
    input  wire [3*C-1:0]   b,
    output reg              out_valid,
    output reg  [3*C:0]     sum
);
    reg             v1;
    reg [3*C-1:0]   a1, b1;

    always @(posedge clk) begin
        if (rst) v1 <= 1'b0;
        else     v1 <= in_valid;
        a1 <= a;
        b1 <= b;
    end

    always @(posedge clk) begin
        if (rst) out_valid <= 1'b0;
        else     out_valid <= v1;
        sum <= a1 + b1;
    end
endmodule
`default_nettype wire
