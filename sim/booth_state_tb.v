`timescale 1ns / 1ps
module booth_state_tb ();
    reg        clk;
    reg        Reset_p;
    reg        start;
    reg  [3:0] multiplicand;
    reg  [3:0] multiplier;
    wire [7:0] product;
    wire       busy;
    wire       done;

    booth_state booth_inst0 (
        .clk         (clk),
        .Reset_p     (Reset_p),
        .start       (start),
        .multiplicand(multiplicand),
        .multiplier  (multiplier),
        .product     (product),
        .busy        (busy),
        .done        (done)
    );

    initial clk = 1'd1;
    always #4 clk = ~clk;

    always #32 multiplier = multiplier + 1'd1;

    initial begin
        multiplicand = 4'b0011;
        multiplier   = 4'b1110;
        start        = 1'd0;


        Reset_p      = 1'd1;
        #201;
        Reset_p = 1'd0;
        #100;
        start = 1'd1;
        #500;
        $stop;
    end
endmodule
