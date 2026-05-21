
module booth_encoder_tb;

    // Parameters

    //Ports
    reg        clk;
    reg  [2:0] code_3b;
    wire       sel_x1;
    wire       sel_x2;
    wire       sel_neg;
    wire       sel_zero;

    booth_encoder booth_encoder_inst (
        .code_3b (code_3b),
        .sel_x1  (sel_x1),
        .sel_x2  (sel_x2),
        .sel_neg (sel_neg),
        .sel_zero(sel_zero)
    );

    always #4 clk = !clk;

    integer i;
    initial begin
        clk     = 1;
        code_3b = 3'd0;
        for (i = 0; i < 100; i++) begin
            code_3b = $urandom;
            @(posedge clk);
        end
    end

endmodule
