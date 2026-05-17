`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 07/18/2025 10:35:30 AM
// Design Name: Bit-Serial Sign/Magnitude LUT
// Module Name: LUT_5I_2O
// Project Name: SC_DSC_MACS
// Target Devices: FPGA  flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Two-bit lookup function used to either pass, invert, or clear a pair
//     of activation bits according to the current sign and magnitude bits.
//
// Dependencies: None
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     In_Data[4] is the magnitude enable bit, In_Data[3] is the sign bit,
//     In_Data[2] is reserved/invalid, and In_Data[1:0] are activation bits.
//
//////////////////////////////////////////////////////////////////////////////////
module LUT_5I_2O(
        input wire [4:0] In_Data,
        output wire [1:0] Out_Data
    );
    
        //In_Data[0] is low-bit data
        //In_Data[1] is high-bit data
        //In_Data[2] is  data-invalid
        //In_Data[3] is sign-bit data
        //In_Data[4] is magn-bit data
    
       assign  Out_Data[0] = In_Data[4] ? (In_Data[3]?(~In_Data[0]):In_Data[0]) : (1'b0);
       assign  Out_Data[1] = In_Data[4] ? (In_Data[3]?(~In_Data[1]):In_Data[1]) : (1'b0);
    
endmodule

