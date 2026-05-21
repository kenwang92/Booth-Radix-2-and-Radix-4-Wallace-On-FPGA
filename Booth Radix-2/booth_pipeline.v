module booth_pipeline (
    input               clk,
    input               Reset_p,
    input               vld_in,
    input  signed [3:0] multiplicand_in,
    input  signed [3:0] multiplier_in,
    output        [7:0] product_out,
    output              vld_out
);
    reg signed [8:0] stg1_p;  // stage 1 product
    reg signed [3:0] stg1_m;  // stage 1 multiplicand
    reg signed       stg1_vld;  // stage 1 valid

    reg signed [8:0] stg2_p;
    reg signed [3:0] stg2_m;
    reg signed       stg2_vld;

    reg signed [8:0] stg3_p;
    reg signed [3:0] stg3_m;
    reg signed       stg3_vld;

    reg signed [8:0] stg4_p;
    reg signed [3:0] stg4_m;
    reg signed       stg4_vld;

    always @(posedge clk or posedge Reset_p) begin
        if (Reset_p) begin
            stg1_vld <= 0;
            stg2_vld <= 0;
            stg3_vld <= 0;
            stg4_vld <= 0;
        end else begin
            // stage 1
            stg1_vld <= vld_in;
            stg1_m   <= multiplicand_in;
            case ({
                multiplier_in[0], 1'b0
            })
                2'b01:   stg1_p <= $signed({multiplicand_in, multiplier_in});
                2'b10:   stg1_p <= $signed({-multiplicand_in, multiplier_in});
                default: stg1_p <= $signed({4'b0000, multiplier_in});
            endcase
            // stage 2
            stg2_vld <= stg1_vld;
            stg2_m   <= stg1_m;
            case (stg1_p[1:0])
                2'b01:   stg2_p <= $signed({stg1_p[8:5] + stg1_m, stg1_p[4:1]});
                2'b10:   stg2_p <= $signed({stg1_p[8:5] - stg1_m, stg1_p[4:1]});
                default: stg2_p <= stg1_p >>> 1'b1;
            endcase
            // stage 3
            stg3_vld <= stg2_vld;
            stg3_m   <= stg2_m;
            case (stg2_p[1:0])
                2'b01:   stg3_p <= $signed({stg2_p[8:5] + stg2_m, stg2_p[4:1]});
                2'b10:   stg3_p <= $signed({stg2_p[8:5] - stg2_m, stg2_p[4:1]});
                default: stg3_p <= stg2_p >>> 1'b1;
            endcase
            // stage 4
            stg4_vld <= stg3_vld;
            stg4_m   <= stg3_m;
            case (stg3_p[1:0])
                2'b01:   stg4_p <= $signed({stg3_p[8:5] + stg3_m, stg3_p[4:1]});
                2'b10:   stg4_p <= $signed({stg3_p[8:5] - stg3_m, stg3_p[4:1]});
                default: stg4_p <= stg3_p >>> 1'b1;
            endcase
        end
    end

    assign product_out = stg4_p[8:1];
    assign vld_out     = stg4_vld;

endmodule
