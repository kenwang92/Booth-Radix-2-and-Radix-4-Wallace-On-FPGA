module booth_pipeline_tb ();

    reg        clk;
    reg        Reset_p;
    reg        vld_in;
    reg  [3:0] multiplicand_in;
    reg  [3:0] multiplier_in;
    wire [7:0] product_out;
    wire       vld_out;

    always #4 clk = ~clk;

    initial begin
        clk             = 1;
        Reset_p         = 1;
        vld_in          = 0;
        multiplicand_in = 0;
        multiplier_in   = 0;
        #201;
        Reset_p = 0;
        #100;
        @(posedge clk);
        vld_in          = 1;
        multiplicand_in = 3;
        multiplier_in   = 2;
        @(posedge clk);
        multiplicand_in = 4;
        multiplier_in   = -3;
        @(posedge clk);
        multiplicand_in = -5;
        multiplier_in   = 2;
        @(posedge clk);
        multiplicand_in = 7;
        multiplier_in   = 6;

        vld_in          = 0;
        repeat (2) @(posedge clk);

        vld_in          = 1;
        multiplicand_in = 2;
        multiplier_in   = 2;
        @(posedge clk);
        vld_in = 0;

        #200;

        $stop;
    end

    booth_pipeline booth_pipeline_inst0 (
        .clk            (clk),
        .Reset_p        (Reset_p),
        .vld_in         (vld_in),
        .multiplicand_in(multiplicand_in),
        .multiplier_in  (multiplier_in),
        .product_out    (product_out),
        .vld_out        (vld_out)
    );
endmodule
