module uart_booth_top (
    input  Clk,
    input  Reset_p,
    input  uart_rx,
    output uart_tx
);
    parameter CLK_FREQ = 50_000_000;
    parameter BAUD_RATE = 115200;

    // UART 內部訊號
    wire        rx_done;
    wire [ 7:0] rx_data;
    reg         tx_start;
    reg  [ 7:0] tx_data;
    wire        tx_done;

    // 1. UART 接收用的原始暫存器
    (* max_fanout = 20 *)reg  [15:0] reg_A;
    (* max_fanout = 20 *)reg  [15:0] reg_B;

    // ====================================================================
    // 【時序收斂核心 1】輸入端隔離暫存器
    // 專職用來餵給乘法器，完全切斷與 UART 接收端的漫長走線干擾
    // ====================================================================
    reg [15:0] reg_A_m, reg_B_m;
    wire [31:0] mul_result;

    // 讓乘法器只跟最乾淨的 _m 暫存器對接
    booth_top multiplier_inst (
        .A(reg_A_m),
        .B(reg_B_m),
        .P(mul_result)
    );

    // ====================================================================
    // 【時序收斂核心 2】輸出端打拍暫存器（保持不變）
    // ====================================================================
    reg [31:0] P_reg;
    always @(posedge Clk) begin
        P_reg <= mul_result;
    end

    // 狀態定義：增加一個 PRE_CALC 狀態，僅需 10 個精簡狀態
    localparam RX_A_HI  = 4'd0,
               RX_A_LO  = 4'd1,
               RX_B_HI  = 4'd2,
               RX_B_LO  = 4'd3,
               PRE_CALC = 4'd4, // 【新增】將資料安全交接給專用暫存器
    CALC = 4'd5,  // 乘法器全速計算，並讓 P_reg 鎖存
    TX_P3 = 4'd6, WAIT_P2 = 4'd7, WAIT_P1 = 4'd8, WAIT_P0 = 4'd9;

    reg [3:0] state;

    // 實例化 UART 模組
    uart_byte_rx #(
        .CLK_FREQ (CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) rx_u (
        .Clk    (Clk),
        .Reset_p(Reset_p),
        .uart_rx(uart_rx),
        .Rx_Done(rx_done),
        .Rx_Data(rx_data)
    );

    uart_byte_tx #(
        .CLK_FREQ (CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) tx_u (
        .Clk     (Clk),
        .Reset_p (Reset_p),
        .Tx_Start(tx_start),
        .Tx_Data (tx_data),
        .uart_tx (uart_tx),
        .Tx_Done (tx_done)
    );

    // 主狀態機邏輯
    always @(posedge Clk or posedge Reset_p) begin
        if (Reset_p) begin
            state    <= RX_A_HI;
            tx_start <= 1'b0;
            tx_data  <= 8'd0;
            reg_A    <= 16'd0;
            reg_B    <= 16'd0;
            reg_A_m  <= 16'd0;
            reg_B_m  <= 16'd0;
        end else begin
            case (state)
                // 順序接收 4 個字節拼裝成 A 和 B
                RX_A_HI: begin
                    tx_start <= 1'b0;
                    if (rx_done) begin
                        reg_A[15:8] <= rx_data;
                        state       <= RX_A_LO;
                    end
                end
                RX_A_LO:
                if (rx_done) begin
                    reg_A[7:0] <= rx_data;
                    state      <= RX_B_HI;
                end
                RX_B_HI:
                if (rx_done) begin
                    reg_B[15:8] <= rx_data;
                    state       <= RX_B_LO;
                end
                RX_B_LO:
                if (rx_done) begin
                    reg_B[7:0] <= rx_data;
                    state      <= PRE_CALC;
                end

                // PRE_CALC 狀態：將資料拷貝到專用輸入暫存器，
                // 這一步能在物理上強迫 Vivado 把 _m 暫存器布在乘法器正門口
                PRE_CALC: begin
                    reg_A_m <= reg_A;
                    reg_B_m <= reg_B;
                    state   <= CALC;
                end

                // CALC 狀態：乘法器 evaluation 週期，結束時 P_reg 完美鎖存結果
                CALC: begin
                    state <= TX_P3;
                end

                // 後續發送邏輯
                TX_P3: begin
                    tx_data  <= P_reg[31:24];
                    tx_start <= 1'b1;
                    state    <= WAIT_P2;
                end

                WAIT_P2: begin
                    tx_start <= 1'b0;
                    if (tx_done) begin
                        tx_data  <= P_reg[23:16];
                        tx_start <= 1'b1;
                        state    <= WAIT_P1;
                    end
                end

                WAIT_P1: begin
                    tx_start <= 1'b0;
                    if (tx_done) begin
                        tx_data  <= P_reg[15:8];
                        tx_start <= 1'b1;
                        state    <= WAIT_P0;
                    end
                end

                WAIT_P0: begin
                    if (tx_done) begin
                        tx_data  <= P_reg[7:0];
                        tx_start <= 1'b1;
                        state    <= RX_A_HI;
                    end
                end

                default: state <= RX_A_HI;
            endcase
        end
    end
endmodule
