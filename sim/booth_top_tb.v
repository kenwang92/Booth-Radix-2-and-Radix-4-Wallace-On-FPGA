
module booth_top_tb;

    // Parameters

    //Ports
    reg                clk;
    reg signed  [15:0] A;
    reg signed  [15:0] B;
    wire signed [31:0] P;

    booth_top booth_top_inst (
        .A(A),
        .B(B),
        .P(P)
    );

    always #4 clk = !clk;

    integer           i;
    reg signed [31:0] test_p;
    initial begin
        clk = 1'b1;
        A   = 16'd0;
        B   = 16'd0;
        for (i = 0; i < 10; i++) begin
            A      = $urandom;
            B      = $urandom;
            test_p = A * B;
            @(posedge clk);
            if (P !== test_p) begin
                $display("err: A:%d B:%d P:%d", A, B, P);
            end
        end
    end

endmodule
