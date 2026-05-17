`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 2026/01/23 11:19:09
// Design Name: DSC Activation Expansion
// Module Name: Dsc_Act_Shift
// Project Name: SC_DSC_MACS
// Target Devices: FPGA  flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Generates shifted and sign-extension partial activation vectors from
//     one signed 8-bit DSC activation input. The outputs are consumed by the
//     two BSMAC banks in DSC mode.
//
// Dependencies: None
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     This module is purely combinational.
//
//////////////////////////////////////////////////////////////////////////////////
module Dsc_Act_Shift(
        input  wire [7:0] Act_8bit,
        output wire [7:0] Shift_Out_0,
        output wire [7:0] Shift_Out_1,
        output wire [7:0] Shift_Out_2,
        output wire [7:0] Shift_Out_3,
        output wire [7:0] Shift_Out_4,
        output wire [7:0] Shift_Out_5,
        output wire [7:0] Shift_Out_6,
        output wire [7:0] Shift_Out_7,
        output wire [7:0] Shift_Out_8,
        output wire [7:0] Shift_Out_9,
        output wire [7:0] Shift_Out_10,
        output wire [7:0] Shift_Out_11,
        output wire [7:0] Shift_Out_12,
        output wire [7:0] Shift_Out_13
    );
    assign Shift_Out_0 = {Act_8bit[7:0]};              
    assign Shift_Out_1 = {Act_8bit[6:0],1'b0};          
    assign Shift_Out_2 = {Act_8bit[5:0],2'b0};         
    assign Shift_Out_3 = {Act_8bit[4:0],3'b0};        
    assign Shift_Out_4 = {Act_8bit[3:0],4'b0};       
    assign Shift_Out_5 = {Act_8bit[2:0],5'b0};      
    assign Shift_Out_6 = {Act_8bit[1:0],6'b0};
    assign Shift_Out_7 = {8{Act_8bit[7]}};
    assign Shift_Out_8 = {{7{Act_8bit[7]}},Act_8bit[7]};
    assign Shift_Out_9 = {{6{Act_8bit[7]}},Act_8bit[7],Act_8bit[6]};
    assign Shift_Out_10= {{5{Act_8bit[7]}},Act_8bit[7],Act_8bit[6],Act_8bit[5]};
    assign Shift_Out_11= {{4{Act_8bit[7]}},Act_8bit[7],Act_8bit[6],Act_8bit[5],Act_8bit[4]};
    assign Shift_Out_12= {{3{Act_8bit[7]}},Act_8bit[7],Act_8bit[6],Act_8bit[5],Act_8bit[4],Act_8bit[3]};
    assign Shift_Out_13= {{2{Act_8bit[7]}},Act_8bit[7],Act_8bit[6],Act_8bit[5],Act_8bit[4],Act_8bit[3],Act_8bit[2]};

endmodule
