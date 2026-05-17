`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Open-source release
// Engineer: Yuanmiao Lin
//
// Create Date: 07/18/2025 11:19:01 AM
// Design Name: Sign-Magnitude Multiply Micro-Block
// Module Name: SMM_0
// Project Name: SC_DSC_MACS
// Target Devices: FPGA / ASIC synthesis flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Two-lane sign-magnitude micro-block used by BSMAC_0. It consumes two
//     activation bytes, two magnitude bits, and two sign bits, then emits a
//     registered partial sum and sign-compensation bits.
//
// Dependencies:
//     LUT_5I_2O, LUT_4I_2O_SM
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     Functional logic is unchanged in this open-source annotated version.
//
//////////////////////////////////////////////////////////////////////////////////
module SMM_0#(
	parameter Activation_Data_width=8
)(
        input  wire                               clk,
        input  wire      [1:0]                    sign_vec,
        input  wire      [1:0]                    Magn_vec,
        input  wire                               macmode,
        input  wire [Activation_Data_width*2-1:0] Activation,
        output reg       [1:0]                     SM_bit,
        output reg  [Activation_Data_width+1:0]    Res
    );
    

    wire  [Activation_Data_width-1:0] Sign_act_0 ;
    wire  [Activation_Data_width-1:0] Sign_act_1 ;

    reg  [Activation_Data_width:0]    Sign_act_2 ;
    reg  [Activation_Data_width:0]    Sign_act_3 ;
    
        //LUT_5I_2O Whether to invert depends on the sign and the corresponding  bls magnitude.
        //In_Data[0] is low-bit data
        //In_Data[1] is high-bit data
        //In_Data[2] is  data-invalid
        //In_Data[3] is sign-bit data
        //In_Data[4] is magn-bit data  
    LUT_5I_2O U1
        (
        .In_Data({Magn_vec[0],sign_vec[0],{1'b0},Activation[1:0]}),
        .Out_Data(Sign_act_0[1:0])
        );
        
    LUT_5I_2O U2
        (
        .In_Data({Magn_vec[0],sign_vec[0],{1'b0},Activation[3:2]}),
        .Out_Data(Sign_act_0[3:2])
        );
        
    LUT_5I_2O U3
        (
        .In_Data({Magn_vec[0],sign_vec[0],{1'b0},Activation[5:4]}),
        .Out_Data(Sign_act_0[5:4])
        );
        
    LUT_5I_2O U4
        (
        .In_Data({Magn_vec[0],sign_vec[0],{1'b0},Activation[7:6]}),
        .Out_Data(Sign_act_0[7:6])
        );
   LUT_5I_2O U5
        (
        .In_Data({Magn_vec[1],sign_vec[1],{1'b0},Activation[9:8]}),
        .Out_Data(Sign_act_1[1:0])
        );
        
    LUT_5I_2O U6
        (
        .In_Data({Magn_vec[1],sign_vec[1],{1'b0},Activation[11:10]}),
        .Out_Data(Sign_act_1[3:2])
        );       
       
    LUT_5I_2O U7
        (
        .In_Data({Magn_vec[1],sign_vec[1],{1'b0},Activation[13:12]}),
        .Out_Data(Sign_act_1[5:4])
        );
        
    LUT_5I_2O U8
        (
        .In_Data({Magn_vec[1],sign_vec[1],{1'b0},Activation[15:14]}),
        .Out_Data(Sign_act_1[7:6])
        );        

    //sign & magn
    wire [1:0] Signed_two_bit;
    LUT_4I_2O_SM UU1
    (
        .In_data({sign_vec,Magn_vec}),
        .Out_data(Signed_two_bit)
    );

    always @(posedge clk ) 
        begin
            Sign_act_2          <=  {macmode&Sign_act_0[7], Sign_act_0};
            Sign_act_3          <=  {macmode&Sign_act_1[7], Sign_act_1};
        end

    always @(posedge clk ) 
        begin
            SM_bit            <=  Signed_two_bit;
            Res               <=  ({macmode&Sign_act_2[8],Sign_act_2} + {macmode&Sign_act_3[8],Sign_act_3});
        end
    
    
endmodule
