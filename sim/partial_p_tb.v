
module partial_p_tb;

    // Parameters

    //Ports
    reg                clk;
    reg signed  [15:0] multiplicand;
    reg                sel_x1;
    reg                sel_x2;
    reg                sel_neg;
    reg                sel_zero;
    wire signed [31:0] pp_row;

    partial_p partial_p_inst (
        .multiplicand(multiplicand),
        .sel_x1      (sel_x1),
        .sel_x2      (sel_x2),
        .sel_neg     (sel_neg),
        .sel_zero    (sel_zero),
        .pp_row      (pp_row)
    );

    always #4 clk = !clk;

    integer i;
    initial begin
        clk          = 1'd1;
        multiplicand = 32'd0;
        sel_x1       = 1'd0;
        sel_x2       = 1'd0;
        sel_neg      = 1'd0;
        sel_zero     = 1'd0;
        for (i = 0; i < 1000; i = i + 1) begin
            multiplicand = $urandom;
            sel_x1       = $urandom;
            sel_x2       = $urandom;
            sel_neg      = $urandom;
            sel_zero     = $urandom;
            @(posedge clk);
        end
    end

endmodule
