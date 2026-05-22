# Booth-Radix-2-and-Radix-4-Wallace-On-FPGA

Reference: https://zhuanlan.zhihu.com/p/143802580

This project implements both the Booth Radix-2 and Booth Radix-4 multiplication algorithms. For the Radix-4 algorithm, an advanced version utilizing a Wallace Tree and verified via ModelSim simulation is also provided. Furthermore, the "Booth Radix-4 Wallace Tree UART" folder contains the files for deploying the 16-bit multiplier onto a Pynq-Z2 FPGA. In this demo, the FPGA receives two 16-bit numbers from a computer via the UART protocol, performs the multiplication, and transmits the result back to the computer.

Booth Radix-4 Wallace Tree In ModelSim
![alt text](<Booth Radix-4 Wallace Tree sim.png>)

Booth Radix-4 Wallace Tree UART Clock Path
![alt text](<clock path.png>)