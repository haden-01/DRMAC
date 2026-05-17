`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 07/18/2025 11:14:34 AM
// Design Name: SC/DSC Bit-Serial MAC
// Module Name: BSMAC_0
// Project Name: SC_DSC_MACS
// Target Devices: FPGA  flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Lower 8-lane bit-serial MAC bank. This bank processes lanes 0 to 7
//     after top-level SC/DSC activation selection. In DSC mode, the middle
//     bits of the accumulator are also exported to BSMAC_1 through
//     Acc_Res_9bit for final DSC result stitching.
//
// Interface Notes:
//     i_a packs eight 8-bit activation values, with lane 0 in the lowest
//     byte. i_w and i_sign provide the corresponding 8 one-bit magnitude
//     and sign controls for the current bit-serial column. i_blsindex,
//     i_shift_value, and i_done are expected to be pipeline-aligned by the
//     top-level wrapper.
//
// Dependencies:
//     SMM_0, adder_8x1b
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     
//
//////////////////////////////////////////////////////////////////////////////////
module BSMAC_0#(
        parameter vector_width  = 8	,
        parameter Activation_Data_width = 8
    )(
        input 	wire								                 i_clk,
        input 	wire								                 i_rst,
        input   wire                                                 i_blsindex,// 1 need accumulation, 0 do not nedd accumulation
        input 	wire	 							                 i_done,// 1 is the last cycle of accumulation, need to output result
        input 	wire	  [1:0]			                             i_shift_value,//for shift value
        input 	wire	  [Activation_Data_width*vector_width-1:0] 	 i_a,// activation vector input
        input 	wire	  [vector_width-1:0] 		                 i_w,// weight vector input
        input   wire      [vector_width-1:0]                         i_sign,// sign bit vector input
        input   wire                                                 i_macmode, //1 is sc, 1 is dsc
        output	wire      [8:0]                                      Acc_Res_9bit,//DSC need mac 0 result in 9bit
        output	reg	      [21:0] 			                         o_result

    );

    wire  [Activation_Data_width+1:0]   RES_SMM[3:0];  
    reg   [Activation_Data_width+2:0]   psum21,psum22;
    reg   [Activation_Data_width+3:0]   psum31;
    reg   [Activation_Data_width+13:0]  Acc_Res;
    reg   [Activation_Data_width+6:0]   shift_res;
    reg                                 macmode_r;

    wire [7:0] SM_bit;
    wire [3:0] SM_bit_acc;

    reg [7:0] SM_bit_acc_shift;


    always@(posedge i_clk ) 
        begin
            macmode_r<=i_macmode;
        end
    // eight SMM operations, each SMM operation will process 2 elements of activation vector
    // and 2 elements of weight vector, and generate relative result
    generate
        genvar i;
        for(i = 0; i < 4; i = i+1) begin:adder
            SMM_0#(
                .Activation_Data_width(Activation_Data_width)
                )SMM_init1
                (
                    .clk(i_clk),
                    .sign_vec(i_sign[2*(i+1)-1:2*i]),
                    .Magn_vec(i_w[2*(i+1)-1:2*i]),
                    .Activation(i_a[Activation_Data_width*2*(i+1)-1:Activation_Data_width*2*i]),
                    .macmode(macmode_r),
                    .SM_bit(SM_bit[2*(i+1)-1:2*i]),// two sign bits And(&) two magnitude bits 
                    .Res(RES_SMM[i])
                );
        end
    endgenerate

// summation of value egiht sign bit vectors
    adder_8x1b uuu1
        (
            .In_data(SM_bit),
            .Out_data(SM_bit_acc)
        );


    always@(posedge i_clk ) 
        begin
            if(i_rst)
                SM_bit_acc_shift<=8'd0;
            else
                SM_bit_acc_shift <= {SM_bit_acc_shift[3:0],SM_bit_acc};//Delayed timing to align with the input of subsequent operations.
        end

    //psum21,psum22
    always@(posedge i_clk ) 
        begin
            if(i_rst) 
                begin
                    psum21 <= {(Activation_Data_width+2){1'b0}};
                    psum22 <= {(Activation_Data_width+2){1'b0}};
                    psum31 <= {(Activation_Data_width+3){1'b0}};
                end
            else 
                begin
                    psum21 <= {macmode_r&RES_SMM[0][9],RES_SMM[0]} + {macmode_r&RES_SMM[1][9],RES_SMM[1]};
                    psum22 <= {macmode_r&RES_SMM[2][9],RES_SMM[2]} + {macmode_r&RES_SMM[3][9],RES_SMM[3]};//add tree
                    psum31 <= ({macmode_r&psum21[10],psum21} + {macmode_r&psum22[10],psum22}) + {SM_bit_acc_shift[7:4]};//SM_bit_acc_shift is used to sign compensation
                end
        end

    //shift_res
    always@(posedge i_clk ) 
        begin
            if(i_rst)
                shift_res <= {(Activation_Data_width+6){1'b0}};
            else
                shift_res <= i_blsindex?({{3{macmode_r&psum31[10]}},psum31}<<i_shift_value):{(Activation_Data_width+10){1'b0}};
        end

    //Acc_Res
    always@(posedge i_clk ) 
        begin
            if(i_rst | i_done)
                Acc_Res <= {(Activation_Data_width+13){1'b0}};
            else
                Acc_Res <= {{7{macmode_r&shift_res[14]}},shift_res} + Acc_Res;
        end
    assign Acc_Res_9bit = Acc_Res[8+:9];//DSC need mac 0 result in 9bit, and the sign bit is the 9th bit
    //result
    always@(posedge i_clk) 
        begin
            if(i_rst)
                o_result <= 22'd0;
            else if(i_done)
                o_result <= Acc_Res;
            else
                o_result <= o_result;
        end

endmodule
