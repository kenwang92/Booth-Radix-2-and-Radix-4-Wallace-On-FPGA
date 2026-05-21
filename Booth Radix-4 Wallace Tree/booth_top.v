module booth_top (
    input  [15:0] A,
    input  [15:0] B,
    output [31:0] P
);
    wire [7:0] n;
    wire [7:0] z;
    wire [7:0] o;
    wire [7:0] t;
    genvar i;
    generate
        for (i = 0; i < 8; i++) begin
            if (i == 0)
                booth_encoder booth_encoder (
                    .code_3b ({B[1:0], 1'b0}),
                    .sel_x1  (o[i]),
                    .sel_x2  (t[i]),
                    .sel_neg (n[i]),
                    .sel_zero(z[i])
                );
            else
                booth_encoder booth_encoder (
                    // 3:1 5:3 7:5
                    .code_3b (B[2*i+1:2*i-1]),
                    .sel_x1  (o[i]),
                    .sel_x2  (t[i]),
                    .sel_neg (n[i]),
                    .sel_zero(z[i])
                );
        end
    endgenerate
    wire [31:0] booth_carries;
    // 對1補數依照n結果+1
    assign booth_carries = {
        17'd0,
        n[7],
        1'b0,
        n[6],
        1'b0,
        n[5],
        1'b0,
        n[4],
        1'b0,
        n[3],
        1'b0,
        n[2],
        1'b0,
        n[1],
        1'b0,
        n[0]
    };
    wire [7:0][31:0] product_r;
    generate
        for (i = 0; i < 8; i++) begin
            partial_p partial_p_inst0 (
                .multiplicand(A),
                .sel_x1      (o[i]),
                .sel_x2      (t[i]),
                .sel_neg     (n[i]),
                .sel_zero    (z[i]),
                .pp_row      (product_r[i])
            );
        end
    endgenerate

    wallace_tree wallace_tree_inst0 (
        .carry  (booth_carries),
        .product(product_r),
        .P      (P)
    );

endmodule
