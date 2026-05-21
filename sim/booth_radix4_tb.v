`timescale 1ns / 1ps
module booth_radix4_tb ();
    reg        clk;
    reg        Reset_p;
    reg        start;
    reg  [3:0] multiplicand;
    reg  [3:0] multiplier;
    wire [7:0] product;
    wire       busy;
    wire       done;

    booth_radix4 booth_radix4_inst0 (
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
    initial begin
        // initial
        multiplicand = 4'b0011;
        multiplier   = 4'b1110;
        start        = 1'd0;
        Reset_p      = 1'd1;
        #21;
        Reset_p = 1'd0;

        @(posedge clk);
        start = 1'd1;
        @(posedge clk);
        start = 1'd0;

        wait (done == 1'b1);
        @(posedge clk);

        // data 2
        multiplicand = 4'b0011;
        multiplier   = 4'b0010;
        @(posedge clk);
        start = 1'd1;
        @(posedge clk);
        start = 1'd0;

        wait (done == 1'b1);
        @(posedge clk);

        // data 3
        multiplicand = 4'b0011;
        multiplier   = 4'b0110;
        @(posedge clk);
        start = 1'd1;
        @(posedge clk);
        start = 1'd0;

        wait (done == 1'b1);
        @(posedge clk);

        #50;
        $stop;
    end
endmodule
