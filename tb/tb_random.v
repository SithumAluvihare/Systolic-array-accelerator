// Self-checking random test for pipelined_adder: 1,000 random additions with
// random gaps, compared with a reference model delayed by the adder latency.
// For flat_adder (latency 2): change the instance name and compare with e2.
`timescale 1ns/1ps
module tb_random;
    localparam C = 16, W = 3*C, N = 1000;

    reg clk = 0, rst = 1, in_valid = 0;
    reg  [W-1:0] a = 0, b = 0;
    wire out_valid;
    wire [W:0] sum;

    pipelined_adder #(.C(C)) dut (.clk(clk), .rst(rst), .in_valid(in_valid),
        .a(a), .b(b), .out_valid(out_valid), .sum(sum));

    always #5 clk = ~clk;

    integer seed = 2026;                 // same seed = same "random" numbers
    integer sent = 0, got = 0, errors = 0;

    // ---------- Part 1: reference model ----------
    reg [W:0] e1, e2, e3;                // e = expected
    always @(posedge clk) begin
        e1 <= a + b;
        e2 <= e1;
        e3 <= e2;
    end

    // ---------- Part 2: send 1,000 random inputs ----------
    initial begin
        $display("seed = %0d", seed);
        repeat (3) @(negedge clk);
        rst = 0;
        while (sent < N) begin
            a = {$random(seed), $random(seed)};
            b = {$random(seed), $random(seed)};
            in_valid = $random(seed);    // 0 or 1, so there are random gaps
            if (in_valid) sent = sent + 1;
            @(negedge clk);
        end
        in_valid = 0;
        repeat (6) @(negedge clk);

        if (got != N) errors = errors + 1;
        if (errors == 0) $display("ALL PASS: %0d random additions", got);
        else             $display("FAILED: %0d errors, %0d of %0d results", errors, got, N);
        $finish;
    end

    // ---------- Part 3: check every result ----------
    always @(negedge clk) if (out_valid === 1'b1) begin
        got = got + 1;
        if (sum !== e3) begin
            errors = errors + 1;
            if (errors <= 5)
                $display("FAIL #%0d: got %h, expected %h", got, sum, e3);
        end
    end
endmodule
