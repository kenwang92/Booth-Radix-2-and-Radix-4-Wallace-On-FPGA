module csa_tb ();
    reg clk;

    localparam WIDTH = 32;

    reg  [WIDTH-1:0] pp_1;
    reg  [WIDTH-1:0] pp_2;
    reg  [WIDTH-1:0] pp_3;
    wire [WIDTH-1:0] sum;
    wire [WIDTH-1:0] carry;

    csa_3_2 #(
        .WIDTH(WIDTH)
    ) csa (
        .pp_1 (pp_1),
        .pp_2 (pp_2),
        .pp_3 (pp_3),
        .sum  (sum),
        .carry(carry)
    );

    initial clk = 1;
    always #4 clk = ~clk;

    integer        i;
    initial begin
        pp_1 = 0;
        pp_2 = 0;
        pp_3 = 0;
        for (i = 0; i < 1000; i = i + 1) begin
            pp_1 = $urandom_range(0, 65535);
            pp_2 = $urandom_range(0, 65535);
            pp_3 = $urandom_range(0, 65535);
            @(posedge clk);
            if ((sum + carry) !== (pp_1 + pp_2 + pp_3)) begin
                $display("err: pp_1:%d pp_2: %d pp_3: %d", pp_1, pp_2, pp_3);
            end
        end
    end
endmodule
