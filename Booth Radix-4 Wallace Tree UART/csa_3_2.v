module csa_3_2 #(
    parameter WIDTH = 32
) (
    input  [WIDTH-1:0] pp_1,
    input  [WIDTH-1:0] pp_2,
    input  [WIDTH-1:0] pp_3,
    output [WIDTH-1:0] sum,
    output [WIDTH-1:0] carry
);

    assign sum   = pp_1 ^ pp_2 ^ pp_3;
    assign carry = ((pp_1 & pp_2) | (pp_3 & (pp_1 ^ pp_2))) << 1;
endmodule
