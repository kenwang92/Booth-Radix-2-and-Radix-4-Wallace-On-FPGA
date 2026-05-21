module booth_encoder (
    input  [2:0] code_3b,
    output       sel_x1,
    output       sel_x2,
    output       sel_neg,
    output       sel_zero
);
    assign sel_neg  = code_3b[2];
    assign sel_zero = (code_3b == 3'b111) || (code_3b == 3'b000);
    assign sel_x2   = (code_3b == 3'b011) || (code_3b == 3'b100);
    assign sel_x1   = !sel_zero && !sel_x2;

endmodule
