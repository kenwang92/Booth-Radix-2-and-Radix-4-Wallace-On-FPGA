module uart_byte_tx (
    input            Clk,
    input            Reset_p,
    input            Tx_Start,
    input      [7:0] Tx_Data,
    output reg       uart_tx,
    output reg       Tx_Done
);

    parameter CLK_FREQ = 125_000_000;
    parameter BAUD_RATE = 115200;
    parameter MCNT_BAUD = CLK_FREQ / BAUD_RATE - 1;

    reg [ 7:0] r_Tx_Data;
    reg [26:0] baud_div_cnt;
    reg        en_baud_cnt;
    reg [ 3:0] bit_cnt;
    // Baud Rate Counter邏輯
    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) r_Tx_Data <= 0;
        else if (Tx_Start && !en_baud_cnt) r_Tx_Data <= Tx_Data;


    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) baud_div_cnt <= 0;
        else if (en_baud_cnt)
            if (baud_div_cnt == MCNT_BAUD) baud_div_cnt <= 0;
            else baud_div_cnt <= baud_div_cnt + 1'b1;
        else baud_div_cnt <= 0;

    // Baud Rate Counter enable邏輯
    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) en_baud_cnt <= 0;
        else if (Tx_Start) en_baud_cnt <= 1;
        else if(bit_cnt==4'd9 && baud_div_cnt==MCNT_BAUD)// 提前讀取停止位，避免連續讀取遺失數據
            en_baud_cnt <= 0;

    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) bit_cnt <= 0;
        else if (en_baud_cnt) begin
            if (baud_div_cnt == MCNT_BAUD)
                if (bit_cnt == 4'd9) bit_cnt <= 0;
                else bit_cnt <= bit_cnt + 1'b1;
        end else bit_cnt <= 0;

    always @(posedge Clk or posedge Reset_p)
        if (Reset_p) uart_tx <= 1'b1;
        else if (en_baud_cnt)
            case (bit_cnt)
                0:       uart_tx <= 1'b0;
                1:       uart_tx <= Tx_Data[0];
                2:       uart_tx <= Tx_Data[1];
                3:       uart_tx <= Tx_Data[2];
                4:       uart_tx <= Tx_Data[3];
                5:       uart_tx <= Tx_Data[4];
                6:       uart_tx <= Tx_Data[5];
                7:       uart_tx <= Tx_Data[6];
                8:       uart_tx <= Tx_Data[7];
                9:       uart_tx <= 1'b1;
                default: uart_tx <= 1'b1;
            endcase
        else uart_tx <= 1'b1;
    always @(posedge Clk or posedge Reset_p) begin
        if (Reset_p) Tx_Done <= 1'b0;
        else if (bit_cnt == 4'd9 && baud_div_cnt == MCNT_BAUD) Tx_Done <= 1'b1;
        else Tx_Done <= 1'b0;
    end

endmodule
