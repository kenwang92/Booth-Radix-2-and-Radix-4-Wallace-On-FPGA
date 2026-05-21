# ====================================================================
# 純 ModelSim 一鍵仿真腳本 (run_sim.do)
# ====================================================================

# 1. 如果當前有舊的仿真在跑，先無情關閉它
quit -sim

# 2. 建立標準 work 仿真庫（如果不存在的話）
if {![file exists work]} {
    vlib work
    vmap work work
}

# 3. 【核心】自動編譯當前資料夾底下所有的 .v 檔案
#    -incr 代表增量編譯（沒改動的檔案不重複編譯，秒速完成）
echo "================ 正在自動編譯所有 Verilog 檔案 ================"
vlog -incr -work work  -sv "sim/*.v"
vlog -incr -work work  -sv "Booth Radix-2/*.v"
vlog -incr -work work  -sv "Booth Radix-4/*.v"
vlog -incr -work work  -sv "Booth Radix-4 Wallace Tree/*.v"
vlog -incr -work work  -sv "Booth Radix-4 Wallace Tree UART/*.v"

# 4. 載入仿真頂層（請在這裡手動修改成你當前要測試的 Testbench 名字）
#    -voptargs="+acc" 保留所有訊號可見度，方便拉波形 
set TOP_LEVEL "booth_tb" 

echo "================ 正在載入頂層模組: $TOP_LEVEL ================"
vsim -voptargs="+acc" work.$TOP_LEVEL

# 5. 開啟底層數據記錄（這樣就算有些訊號一開始沒拉進波形，事後也能直接看歷史紀錄）
log -r /*

# 6. 自動開啟波形、結構與訊號視窗 
view wave
view structure
view signals
radix -default decimal

# 7. 自動把頂層 Testbench 的所有訊號拉進波形視窗 [cite: 119]
#    [catch] 可以避免因為重複加入而噴出警告
if { [catch {[add wave -position insertpoint sim:/$TOP_LEVEL/*]}] } {
    add wave *
}

TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 200      ;# 拉寬訊號名稱欄位，避免字被切掉
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1     ;# 【神設定】隱藏冗長的 /tb_top/ 階層路徑，只留訊號名！
configure wave -rowmargin 4
configure wave -childrowmargin 2

# 4. 全自動全屏顯示波形
update
wave zoom full
# 8. 全速執行仿真（你可以改成 run -all 或是具體時間） 
echo "================ 仿真開始運行 ================"
run 2000ns