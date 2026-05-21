module wallace_tree (
    input  [31:0]       carry,
    input  [ 7:0][31:0] product,
    output [31:0]       P
);

    wire [31:0] sum_0;
    wire [31:0] car_0;
    csa_3_2 csa_3_2_inst0 (
        .pp_1 (product[0]),
        .pp_2 (product[1] << 2),
        .pp_3 (product[2] << 4),
        .sum  (sum_0),
        .carry(car_0)
    );
    wire [31:0] sum_1;
    wire [31:0] car_1;
    csa_3_2 csa_3_2_inst1 (
        .pp_1 (product[3] << 6),
        .pp_2 (product[4] << 8),
        .pp_3 (product[5] << 10),
        .sum  (sum_1),
        .carry(car_1)
    );
    wire [31:0] sum_2;
    wire [31:0] car_2;
    csa_3_2 csa_3_2_inst2 (
        .pp_1 (sum_0),
        .pp_2 (car_0),
        .pp_3 (sum_1),
        .sum  (sum_2),
        .carry(car_2)
    );
    wire [31:0] sum_3;
    wire [31:0] car_3;
    csa_3_2 csa_3_2_inst3 (
        .pp_1 (car_1),
        .pp_2 (product[6] << 12),
        .pp_3 (product[7] << 14),
        .sum  (sum_3),
        .carry(car_3)
    );
    wire [31:0] sum_4;
    wire [31:0] car_4;
    csa_3_2 csa_3_2_inst4 (
        .pp_1 (sum_2),
        .pp_2 (car_2),
        .pp_3 (sum_3),
        .sum  (sum_4),
        .carry(car_4)
    );
    wire [31:0] sum_5;
    wire [31:0] car_5;
    csa_3_2 csa_3_2_inst5 (
        .pp_1 (sum_4),
        .pp_2 (car_4),
        .pp_3 (car_3),
        .sum  (sum_5),
        .carry(car_5)
    );

    assign P = sum_5 + car_5 + carry;
endmodule
