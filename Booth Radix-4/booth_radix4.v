module booth_radix4 (
    input               clk,
    input               Reset_p,
    input               start,
    input  signed [3:0] multiplicand,
    input  signed [3:0] multiplier,
    output        [7:0] product,
    output reg          busy,
    output reg          done
);
    reg signed  [8:0] product_r;
    reg         [2:0] cnt;

    wire signed [4:0] m_x1 = $signed(multiplicand);
    wire signed [4:0] m_x2 = $signed({multiplicand, 1'b0});
    wire signed [4:0] m_n_x1 = -m_x1;
    wire signed [4:0] m_n_x2 = -m_x2;

    assign product = (cnt == 3'd2) ? product_r[8:1] : 0;

    always @(posedge clk or posedge Reset_p) begin
        if (Reset_p) begin
            product_r <= 0;
            cnt       <= 0;
            busy      <= 0;
            done      <= 0;
        end else if (start && !busy) begin
            // initial
            case (multiplier[1:0])
                2'b01:   product_r <= $signed({m_x1, multiplier[3:1]});
                2'b11:   product_r <= $signed({m_n_x1, multiplier[3:1]});
                2'b10:   product_r <= $signed({m_n_x2, multiplier[3:1]});
                default: product_r <= $signed({5'd0, multiplier[3:1]});
            endcase
            busy <= 1;
            done <= 0;
            cnt  <= 1;
        end else if (busy) begin
            if (cnt < 2) begin
                case (product_r[2:0])
                    3'b001, 3'b010:
                    product_r <= $signed({$signed(product_r[8:5]) + m_x1, product_r[4:2]});
                    3'b011: product_r <= $signed({$signed(product_r[8:5]) + m_x2, product_r[4:2]});
                    3'b101, 3'b110:
                    product_r <= $signed({$signed(product_r[8:5]) + m_n_x1, product_r[4:2]});
                    3'b100:
                    product_r <= $signed({$signed(product_r[8:5]) + m_n_x2, product_r[4:2]});
                    default: product_r <= product_r >>> 2;
                endcase
                cnt <= cnt + 1'b1;
            end else begin
                busy <= 0;
                done <= 1;
            end
        end

    end

endmodule
