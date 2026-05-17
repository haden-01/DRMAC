`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 07/19/2025 09:53:59 PM
// Design Name: Sign-Magnitude Helper LUT
// Module Name: LUT_4I_2O_SM
// Project Name: SC_DSC_MACS
// Target Devices: FPGA flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Computes sign-compensation bits from two sign bits and two magnitude
//     bits. Used by the SMM blocks in the bit-serial MAC datapath.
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
module LUT_4I_2O_SM(
        input [3:0]   In_data,
        output [1:0]  Out_data
    );
    
//        In_data[0] is Magn-low-bit,  In_data[1] is Magn-high-bit
//        In_data[2] is Sign-low-bit,  In_data[3] is Sign-high-bit

        assign Out_data[0] = In_data[0]&In_data[2];
        assign Out_data[1] = In_data[1]&In_data[3];
endmodule
