// Self-checking smoke test for pipelined_adder: 8 directed cases plus a latency check.
`timescale 1ns/1ps
module tb_smoke;
    localparam C = 16, W = 3*C, N = 8;

    reg clk = 0, rst = 1, in_valid = 0;
    reg  [W-1:0] a = 0, b = 0;
    wire out_valid;
    wire [W:0] sum;

    pipelined_adder #(.C(C)) dut (.clk(clk), .rst(rst), .in_valid(in_valid),
        .a(a), .b(b), .out_valid(out_valid), .sum(sum));

    always #5 clk = ~clk;                // 100 MHz

    reg [W-1:0] ta [0:N-1], tb [0:N-1];
    reg [W:0] want;
    integer i, got = 0, errors = 0, cycle = 0, first_in = -1, first_out = -1;

    initial begin
        ta[0]=48'd3;              tb[0]=48'd4;               // no carries
        ta[1]=48'h0000_0000_FFFF; tb[1]=48'd1;               // carry low -> mid
        ta[2]=48'h0000_FFFF_0000; tb[2]=48'h0000_0001_0000;  // carry mid -> high
        ta[3]=48'h0000_FFFF_FFFF; tb[3]=48'd1;               // carry through both
        ta[4]=48'hFFFF_FFFF_FFFF; tb[4]=48'd1;               // carry out of the top
        ta[5]=48'hFFFF_FFFF_FFFF; tb[5]=48'hFFFF_FFFF_FFFF;  // largest sum
        ta[6]=48'h1234_5678_9ABC; tb[6]=48'h1111_1111_1111;
        ta[7]=48'd0;              tb[7]=48'd0;


        repeat (3) @(negedge clk);
        rst = 0;
        for (i = 0; i < N; i = i + 1) begin   // new inputs EVERY cycle
            in_valid = 1; a = ta[i]; b = tb[i];
            @(negedge clk);
        end
        in_valid = 0; a = 0; b = 0;
        repeat (6) @(negedge clk);

        if (got != N) begin
            $display("FAIL: expected %0d results, got %0d", N, got);
            errors = errors + 1;
        end
        if (first_out - first_in != 3) begin
            $display("FAIL: latency is %0d cycles, expected 3", first_out - first_in);
            errors = errors + 1;
        end
        if (errors == 0) $display("ALL PASS: %0d results, latency 3 cycles", N);
        else             $display("%0d error(s)", errors);
        $finish;
    end

    // Count clock edges; note the edge-to-edge distance from input to output
    always @(posedge clk) begin
        cycle <= cycle + 1;
        if (in_valid && !rst && first_in < 0) first_in <= cycle;
    end

    always @(negedge clk) if (out_valid === 1'b1) begin
        if (first_out < 0) first_out = cycle;
        if (got < N) begin
            want = ta[got] + tb[got];
            if (sum !== want) begin
                $display("FAIL #%0d: %h + %h = %h, expected %h", got, ta[got], tb[got], sum, want);
                errors = errors + 1;
            end else $display("ok   #%0d: %h + %h = %h", got, ta[got], tb[got], sum);
        end
        got = got + 1;
    end
endmodule
