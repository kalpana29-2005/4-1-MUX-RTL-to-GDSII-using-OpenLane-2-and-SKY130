`timescale 1ns/1ps
module tb_mux4to1;
    reg a, b, c, d;
    reg [1:0] sel;
    wire y;
    integer errors = 0;

    mux4to1 dut (.a(a), .b(b), .c(c), .d(d), .sel(sel), .y(y));

    task check(input expected);
        begin
            #1;
            if (y !== expected) begin
                $display("FAIL: sel=%b y=%b expected=%b", sel, y, expected);
                errors = errors + 1;
            end else
                $display("PASS: sel=%b y=%b", sel, y);
        end
    endtask

    initial begin
        a = 1; b = 0; c = 1; d = 0;
        sel = 2'b00; check(a);
        sel = 2'b01; check(b);
        sel = 2'b10; check(c);
        sel = 2'b11; check(d);

        a = 0; b = 1; c = 0; d = 1;   // inverted inputs
        sel = 2'b00; check(a);
        sel = 2'b01; check(b);
        sel = 2'b10; check(c);
        sel = 2'b11; check(d);

        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
