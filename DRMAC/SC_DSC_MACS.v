`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 2026/05/09
// Design Name: SC/DSC Bit-Serial MAC Array
// Module Name: SC_DSC_MACS
// Project Name: SC_DSC_MACS
// Target Devices: FPGA  flow
// Tool Versions: Vivado-compatible Verilog
// Description:
//     Top-level wrapper for two 8-lane bit-serial MAC banks. The design
//     supports two input modes:
//       * DSC mode (i_macmode = 0): one signed 8-bit activation is expanded
//         into shifted partial activations and multiplied by sign-magnitude
//         encoded weights. The final DSC result is o_result_dsc.
//       * SC mode  (i_macmode = 1): sixteen signed 8-bit activations are
//         processed as two 8-lane MAC groups. The final SC results are
//         o_result_mac0 and o_result_mac1.
//
// Input Rules:
//     1. All data and control fields for one input sample/column are applied
//        in the same clock cycle.
//     2. i_macmode should remain stable during one operation window and may
//        be changed only after the current pipeline has been drained.
//     3. DSC mode:
//          - i_dsc_act is the only activation input used by the datapath.
//          - i_sc_act is ignored by the reference use model and can be tied 0.
//          - i_w[7:0] and i_w[15:8] carry the two mirrored 8-bit weight
//            fields used by the lower and upper MAC banks.
//          - i_w[7] and i_w[15] are normally 0 when the lower 7 bits encode
//            the weight magnitude.
//          - i_sign usually contains the replicated sign bit for the DSC
//            signed-magnitude weight.
//          - i_shift_value is normally 0.
//          - i_blsindex is asserted for valid samples.
//          - i_done is asserted with the last input sample; this wrapper
//            delays it to the accumulator output stage.
//     4. SC mode:
//          - i_sc_act packs act0 in bits [7:0], act1 in [15:8], ..., act15
//            in [127:120]. act0..act7 map to o_result_mac0; act8..act15 map
//            to o_result_mac1.
//          - i_w supplies one magnitude bit-column for the 16 weights.
//            i_w[k] is magnitude_bit[column][k].
//          - i_sign supplies the 16 sign bits. weight[k] is interpreted as
//            sign[k] ? -magnitude[k] : magnitude[k].
//          - i_shift_value is the bit-column index of the nonzero magnitude
//            column currently being supplied.
//          - All-zero columns may be skipped. For skipped cycles, deassert
//            i_blsindex or do not issue a valid column.
//          - i_done is asserted with the last nonzero bit-column; this wrapper
//            delays it to the accumulator output stage.
//
// Dependencies:
//     Dsc_Act_Shift, BSMAC_0, BSMAC_1
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Added top-level control delay alignment
// Revision 0.03 - Open-source comments and input rules added
// Additional Comments:
// 
//
//////////////////////////////////////////////////////////////////////////////////
module SC_DSC_MACS #(
    parameter vector_width  = 8,
    parameter Activation_Data_width = 8
)(
    input  wire                                                   i_clk,
    input  wire                                                   i_rst,
    input  wire                                                   i_macmode,
    input  wire                                                   i_blsindex,
    input  wire                                                   i_done,
    input  wire      [1:0]                                        i_shift_value,
    input  wire      [Activation_Data_width-1:0]                  i_dsc_act,
    input  wire      [Activation_Data_width*vector_width*2-1:0]   i_sc_act,
    input  wire      [vector_width*2-1:0]                         i_w,
    input  wire      [vector_width*2-1:0]                         i_sign,
    output wire      [21:0]                                       o_result_mac0,
    output wire      [21:0]                                       o_result_mac1,
    output wire      [21:0]                                       o_result_dsc
);

wire [Activation_Data_width-1:0] dsc_shift_0;
wire [Activation_Data_width-1:0] dsc_shift_1;
wire [Activation_Data_width-1:0] dsc_shift_2;
wire [Activation_Data_width-1:0] dsc_shift_3;
wire [Activation_Data_width-1:0] dsc_shift_4;
wire [Activation_Data_width-1:0] dsc_shift_5;
wire [Activation_Data_width-1:0] dsc_shift_6;
wire [Activation_Data_width-1:0] dsc_shift_7;
wire [Activation_Data_width-1:0] dsc_shift_8;
wire [Activation_Data_width-1:0] dsc_shift_9;
wire [Activation_Data_width-1:0] dsc_shift_10;
wire [Activation_Data_width-1:0] dsc_shift_11;
wire [Activation_Data_width-1:0] dsc_shift_12;
wire [Activation_Data_width-1:0] dsc_shift_13;

wire [Activation_Data_width*vector_width-1:0] mac0_a_dsc;
wire [Activation_Data_width*vector_width-1:0] mac1_a_dsc;
wire [Activation_Data_width*vector_width-1:0] mac0_a;
wire [Activation_Data_width*vector_width-1:0] mac1_a;

wire [8:0] acc_res_9bit;

reg  [3:0] blsindex_d;
reg  [1:0] shift_value_d0;
reg  [1:0] shift_value_d1;
reg  [1:0] shift_value_d2;
reg  [1:0] shift_value_d3;
reg  [5:0] done_d;

assign mac0_a_dsc = {8'b0, dsc_shift_6, dsc_shift_5, dsc_shift_4,
                     dsc_shift_3, dsc_shift_2, dsc_shift_1, dsc_shift_0};

assign mac1_a_dsc = {8'b0, dsc_shift_13, dsc_shift_12, dsc_shift_11,
                     dsc_shift_10, dsc_shift_9, dsc_shift_8, dsc_shift_7};

assign mac0_a = i_macmode ? i_sc_act[Activation_Data_width*vector_width-1:0]
                           : mac0_a_dsc;

assign mac1_a = i_macmode ? i_sc_act[Activation_Data_width*vector_width*2-1:
                                     Activation_Data_width*vector_width]
                           : mac1_a_dsc;

always @(posedge i_clk) begin
    if (i_rst) begin
        blsindex_d     <= 4'd0;
        shift_value_d0 <= 2'd0;
        shift_value_d1 <= 2'd0;
        shift_value_d2 <= 2'd0;
        shift_value_d3 <= 2'd0;
        done_d         <= 6'd0;
    end else begin
        blsindex_d     <= {blsindex_d[2:0], i_blsindex};

        shift_value_d0 <= i_shift_value;
        shift_value_d1 <= shift_value_d0;
        shift_value_d2 <= shift_value_d1;
        shift_value_d3 <= shift_value_d2;

        done_d         <= {done_d[4:0], i_done};
    end
end

Dsc_Act_Shift u_dsc_act_shift (
    .Act_8bit    (i_dsc_act),
    .Shift_Out_0 (dsc_shift_0),
    .Shift_Out_1 (dsc_shift_1),
    .Shift_Out_2 (dsc_shift_2),
    .Shift_Out_3 (dsc_shift_3),
    .Shift_Out_4 (dsc_shift_4),
    .Shift_Out_5 (dsc_shift_5),
    .Shift_Out_6 (dsc_shift_6),
    .Shift_Out_7 (dsc_shift_7),
    .Shift_Out_8 (dsc_shift_8),
    .Shift_Out_9 (dsc_shift_9),
    .Shift_Out_10(dsc_shift_10),
    .Shift_Out_11(dsc_shift_11),
    .Shift_Out_12(dsc_shift_12),
    .Shift_Out_13(dsc_shift_13)
);

BSMAC_0 #(
    .vector_width(vector_width),
    .Activation_Data_width(Activation_Data_width)
) u_mac0 (
    .i_clk        (i_clk),
    .i_rst        (i_rst),
    .i_blsindex   (blsindex_d[3]),
    .i_done       (done_d[5]),
    .i_shift_value(shift_value_d3),
    .i_a          (mac0_a),
    .i_w          (i_w[vector_width-1:0]),
    .i_sign       (i_sign[vector_width-1:0]),
    .i_macmode    (i_macmode),
    .Acc_Res_9bit (acc_res_9bit),
    .o_result     (o_result_mac0)
);

BSMAC_1 #(
    .vector_width(vector_width),
    .Activation_Data_width(Activation_Data_width)
) u_mac1 (
    .i_clk        (i_clk),
    .i_rst        (i_rst),
    .i_blsindex   (blsindex_d[3]),
    .i_done       (done_d[5]),
    .i_shift_value(shift_value_d3),
    .i_a          (mac1_a),
    .i_w          (i_w[vector_width*2-1:vector_width]),
    .i_sign       (i_sign[vector_width*2-1:vector_width]),
    .i_macmode    (i_macmode),
    .Acc_Res_9bit (acc_res_9bit),
    .o_result     (o_result_mac1)
);

assign o_result_dsc = {o_result_mac1[13:0], o_result_mac0[7:0]};

endmodule
