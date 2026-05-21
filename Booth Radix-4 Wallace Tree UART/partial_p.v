module partial_p (
    input  signed [15:0] multiplicand,
    input                sel_x1,
    input                sel_x2,
    input                sel_neg,
    input                sel_zero,
    output signed [31:0] pp_row
);

    wire signed [31:0] sign_ext = $signed(multiplicand);

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : gen_pp_bits
            wire mux_out;
            // 第n位如果sel_x1輸出第n位否則輸出n-1位
            if (i == 0) assign mux_out = (sel_x1 & sign_ext[0]) | (sel_x2 & 1'b0);
            else assign mux_out = (sel_x1 & sign_ext[i]) | (sel_x2 & sign_ext[i-1]);
            // 2補數變成1補數，還需要另外+1
            assign pp_row[i] = mux_out ^ sel_neg;
        end
    endgenerate

    // assign pp_row = sel_zero ?  9'sb0 :
    //                 sel_neg  ?  (sel_x2 ? -(sign_ext << 1) : -sign_ext):
    //                             (sel_x2 ?  (sign_ext << 1) :  sign_ext);
endmodule
