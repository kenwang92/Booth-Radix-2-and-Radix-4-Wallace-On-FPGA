module booth_state (
    input               clk,
    input               Reset_p,
    input               start,
    input  signed [3:0] multiplicand,
    input  signed [3:0] multiplier,
    output reg    [7:0] product,
    output reg          busy,
    output reg          done
);
    parameter IDLE = 2'b00;
    parameter CALC = 2'b01;
    parameter DONE = 2'b10;

    reg signed [8:0] product_r;
    reg        [1:0] state;
    reg        [2:0] cnt;
    always @(posedge clk or posedge Reset_p) begin
        if (Reset_p) begin
            product   <= 0;
            product_r <= 0;
            cnt       <= 0;
            busy      <= 0;
            done      <= 0;
            state     <= 2'b00;
        end else
            case (state)
                IDLE: begin
                    if (start && !busy) begin
                        product_r <= $signed(
                            {4'b0000 + (multiplier[0] == 1'b1) ? (-multiplicand) : 0, multiplier}
                        );
                        cnt <= 1;
                        busy <= 1;
                        done <= 0;
                        state <= CALC;
                    end
                end
                CALC:
                if (cnt <= 3) begin
                    case (product_r[1:0])
                        2'b01:
                        product_r <= $signed({product_r[8:5] + multiplicand, product_r[4:1]});
                        2'b10:
                        product_r <= $signed({product_r[8:5] - multiplicand, product_r[4:1]});
                        default: product_r <= product_r >>> 1'b1;
                    endcase
                    cnt <= cnt + 1;
                end else state <= DONE;
                DONE: begin
                    busy    <= 0;
                    done    <= 1;
                    product <= product_r[8:1];
                    state   <= IDLE;
                end
                default: ;
            endcase
    end

endmodule
