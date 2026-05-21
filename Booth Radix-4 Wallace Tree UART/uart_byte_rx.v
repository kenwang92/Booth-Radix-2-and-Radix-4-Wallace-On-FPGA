module uart_byte_rx (
    Clk,
    Reset_p,
    uart_rx,
    Rx_Done,
    Rx_Data
);
    input Clk;
    input uart_rx;
    input Reset_p;
    output reg [7:0] Rx_Data;
    output reg Rx_Done;

    parameter CLK_FREQ = 125_000_000;
    parameter BAUD_RATE = 115200;
    parameter MCNT_BAUD = CLK_FREQ / BAUD_RATE - 1;
    parameter MCNT_BAUD_MID = MCNT_BAUD / 2;

    reg  [ 7:0] r_Rx_Data;
    reg  [26:0] baud_div_cnt;
    reg         en_baud_cnt;
    reg  [ 3:0] bit_cnt;

    wire        w_Rx_Done;
    wire        nedge_uart_rx;
    reg dff0_uart_rx, dff1_uart_rx, r_uart_rx;
    // Baud Rate Counter邏輯
    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) baud_div_cnt <= 0;
        else if (en_baud_cnt)
            if (baud_div_cnt == MCNT_BAUD) baud_div_cnt <= 0;
            else baud_div_cnt <= baud_div_cnt + 1'd1;
        else baud_div_cnt <= 0;

    // uart信號邊緣檢測邏輯
    always @(posedge Clk) begin
        dff0_uart_rx <= uart_rx;
        dff1_uart_rx <= dff0_uart_rx;
        r_uart_rx    <= dff1_uart_rx;
    end

    assign nedge_uart_rx = (dff1_uart_rx == 0) && (r_uart_rx == 1);
    // Baud Rate Counter enable邏輯
    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) en_baud_cnt <= 0;
        else if (nedge_uart_rx) en_baud_cnt <= 1;
        else if((bit_cnt==0) && (dff1_uart_rx==1 )&& (baud_div_cnt==MCNT_BAUD_MID))// 處理glitch
            en_baud_cnt <= 0;
        else if(bit_cnt==4'd9 && (baud_div_cnt==MCNT_BAUD_MID))// 提前讀取停止位，避免連續讀取遺失數據
            en_baud_cnt <= 0;

    always @(posedge Clk or posedge Reset_p) begin
        if (Reset_p) bit_cnt <= 0;
        else if (en_baud_cnt) begin
            if (baud_div_cnt == MCNT_BAUD) begin
                if (bit_cnt == 4'd9) bit_cnt <= 0;
                else bit_cnt <= bit_cnt + 1'b1;
            end
        end else bit_cnt <= 0;
    end
    // Rx接收邏輯
    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) r_Rx_Data <= 8'd0;
        else if (en_baud_cnt && (baud_div_cnt == MCNT_BAUD_MID))
            case (bit_cnt)
                4'd1:    r_Rx_Data[0] <= dff1_uart_rx;
                4'd2:    r_Rx_Data[1] <= dff1_uart_rx;
                4'd3:    r_Rx_Data[2] <= dff1_uart_rx;
                4'd4:    r_Rx_Data[3] <= dff1_uart_rx;
                4'd5:    r_Rx_Data[4] <= dff1_uart_rx;
                4'd6:    r_Rx_Data[5] <= dff1_uart_rx;
                4'd7:    r_Rx_Data[6] <= dff1_uart_rx;
                4'd8:    r_Rx_Data[7] <= dff1_uart_rx;
                default: ;
            endcase
    // 接收完成Tag
    assign w_Rx_Done = (en_baud_cnt && (baud_div_cnt == MCNT_BAUD_MID) && (bit_cnt == 4'd9));
    always @(posedge Clk or posedge Reset_p) begin
        if (Reset_p) begin
            Rx_Done <= 1'b0;
            Rx_Data <= 8'd0;
        end else if (w_Rx_Done) begin
            Rx_Done <= 1'b1;
            Rx_Data <= r_Rx_Data;
        end else begin
            Rx_Done <= 1'b0;
        end
    end
endmodule
