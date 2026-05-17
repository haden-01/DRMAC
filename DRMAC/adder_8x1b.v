`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 07/19/2025 09:09:14 PM
// Design Name: SC/DSC Bit-Serial MAC Support Logic
// Module Name: adder_8x1b
// Project Name: SC_DSC_MACS
// Target Devices: FPGA  flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Combinational population-count adder for eight 1-bit inputs.
//     The 4-bit output is used as sign-compensation information in the
//     bit-serial multiply-accumulate and mac0  datapath.
//
// Dependencies: None
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     This module is purely combinational and contains no state.
//
//////////////////////////////////////////////////////////////////////////////////
module adder_8x1b(
        input [7:0] In_data,
        output [3:0] Out_data
        
    );
    
//        assign Out_data = In_data[7] + In_data[6] + In_data[5] + In_data[4] + In_data[3] + In_data[2] + In_data[1] + In_data[0];

    //    four-stage adder implementation
    
        // first-stage
    wire [1:0] psum0_0,psum0_1,psum0_2;
    
    assign psum0_0 =  In_data[2] + In_data[1] + In_data[0];     
    assign psum0_1 =  In_data[5] + In_data[4] + In_data[3]; 
    assign psum0_2 =  In_data[7] + In_data[6];    

        // second-stage
    wire [1:0] psum1_0,psum1_1; 

    assign psum1_0 = psum0_0[0] + psum0_1[0] + psum0_2[0];
    assign psum1_1 = psum0_0[1] + psum0_1[1] + psum0_2[1];
    assign Out_data[0] = psum1_0[0];

        // third-stage
    wire [1:0] psum2_0;

    assign psum2_0 = psum1_0[1] + psum1_1[0];
    assign Out_data[1] = psum2_0[0];

        // four-stage
    assign Out_data[3:2] = psum2_0[1] + psum1_1[1];
        
endmodule
