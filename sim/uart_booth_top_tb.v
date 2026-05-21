`timescale 1ns / 1ps

module uart_booth_top_tb;

    reg  Clk;
    reg  Reset_p;
    reg  uart_rx;
    wire uart_tx;

    // 實例化頂層模組
    uart_booth_top #(
        .CLK_FREQ (50_000_000),  // 配合你在 Clock Wizard 降頻後的 50MHz
        .BAUD_RATE(115200)
    ) uut (
        .Clk    (Clk),
        .Reset_p(Reset_p),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx)
    );

    // 產生 50MHz 時脈 (週期 20ns)
    initial Clk = 0;
    always #10 Clk = ~Clk;

    // 115200 波特率下，傳送 1 位元需要的時間 (1s / 115200 = 8680ns)
    localparam BIT_PERIOD = 8680;

    // 模擬 PC 發送一個字節給 FPGA 的任務
    task uart_send_byte(input [7:0] data);
        integer i;
        begin
            uart_rx = 1'b0;
            #BIT_PERIOD;  // 起始位元
            for (i = 0; i < 8; i = i + 1) begin
                uart_rx = data[i];  // 8位數據 (LSB優先)
                #BIT_PERIOD;
            end
            uart_rx = 1'b1;
            #BIT_PERIOD;  // 停止位元
            #2000;  // 字節間延遲
        end
    endtask

    // 模擬接收 FPGA 回傳位元組的監聽邏輯
    reg [7:0] rx_buffer[0:3];
    task uart_receive_4bytes();
        integer b, i;
        begin
            for (b = 0; b < 4; b = b + 1) begin
                @(negedge uart_tx);  // 等待起始位元
                #(BIT_PERIOD / 2);  // 跳到起始位元正中間

                // 順序採樣 8 個位元
                for (i = 0; i < 8; i = i + 1) begin
                    #BIT_PERIOD;
                    rx_buffer[b][i] = uart_tx;
                end
                #BIT_PERIOD;  // 等待停止位元結束
            end

            $display(" FPGA  Hex : %h %h %h %h", rx_buffer[0], rx_buffer[1],
                     rx_buffer[2], rx_buffer[3]);
        end
    endtask

    initial begin
        Reset_p = 1'b1;
        uart_rx = 1'b1;
        #200;
        Reset_p = 1'b0;
        #200;

        $display("================ test ================");

        // ----------------------------------------------------------------
        // 測試測資：計算 0x03E8 (1000) * 0x00C8 (200) = 0x00030D40 (200000)
        // ----------------------------------------------------------------
        $display("\n[test] PC:A = 16'h03E8, B = 16'h00C8");

        // 分叉並行處理：一邊發送，另一邊開機監聽回傳
        fork
            begin
                // 依序發送 A高、A低、B高、B低
                uart_send_byte(8'h03);
                uart_send_byte(8'hE8);
                uart_send_byte(8'h00);
                uart_send_byte(8'hC8);
            end
            begin
                uart_receive_4bytes();
            end
        join

        // ----------------------------------------------------------------
        // 測試測資：有號數負數相乘 5 * -4 (0x0005 * 0xFFFC = 0xFFFFFFEC)
        // ----------------------------------------------------------------
        $display("\n[test] PC: A = 16'h0005, B = 16'hFFFC");
        fork
            begin
                uart_send_byte(8'h00);
                uart_send_byte(8'h05);
                uart_send_byte(8'hFF);
                uart_send_byte(8'hFC);
            end
            begin
                uart_receive_4bytes();
            end
        join

        $display("\n================ test end ================");
        $finish;
    end

endmodule
