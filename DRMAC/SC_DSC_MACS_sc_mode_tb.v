`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 2026/05/09
// Design Name: SC/DSC Bit-Serial MAC Array Verification
// Module Name: SC_DSC_MACS_sc_mode_tb
// Project Name: SC_DSC_MACS
// Target Devices: Simulation only
// Tool Versions: Vivado-compatible Verilog testbench
// Description:
//     SC-mode testbench. It applies sixteen 8-bit activations and one
//     nonzero magnitude bit-column, then compares o_result_mac0 and
//     o_result_mac1 with the expected two 8-lane MAC results.
//
// Test Rules:
//     i_macmode is 1. i_sc_act packs act0 in [7:0] and act15 in [127:120].
//     i_w supplies the current 16-lane magnitude bit-column, i_sign supplies
//     the 16 sign bits, and i_shift_value identifies the column index.
//
// Dependencies:
//     SC_DSC_MACS and its RTL dependencies
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Open-source comments added
// Additional Comments:
//     Simulation-only code; not intended for synthesis.
//
//////////////////////////////////////////////////////////////////////////////////
module SC_DSC_MACS_sc_mode_tb();

    parameter Activation_Data_width = 8;
    parameter vector_width = 8;

    reg                                                   i_clk;
    reg                                                   i_rst;
    reg                                                   i_macmode;
    reg                                                   i_blsindex;
    reg                                                   i_done;
    reg    [1:0]                                          i_shift_value;
    reg    [Activation_Data_width-1:0]                    i_dsc_act;
    reg    [Activation_Data_width*vector_width*2-1:0]     i_sc_act;
    reg    [vector_width*2-1:0]                           i_w;
    reg    [vector_width*2-1:0]                           i_sign;

    wire   [21:0]                                         o_result_mac0;
    wire   [21:0]                                         o_result_mac1;
    wire   [21:0]                                         o_result_dsc;

    reg    [21:0]                                         expected_mac0;
    reg    [21:0]                                         expected_mac1;

    always #5 i_clk = ~i_clk;

    SC_DSC_MACS #(
        .vector_width(vector_width),
        .Activation_Data_width(Activation_Data_width)
    ) u_dut (
        .i_clk        (i_clk),
        .i_rst        (i_rst),
        .i_macmode    (i_macmode),
        .i_blsindex   (i_blsindex),
        .i_done       (i_done),
        .i_shift_value(i_shift_value),
        .i_dsc_act    (i_dsc_act),
        .i_sc_act     (i_sc_act),
        .i_w          (i_w),
        .i_sign       (i_sign),
        .o_result_mac0(o_result_mac0),
        .o_result_mac1(o_result_mac1),
        .o_result_dsc (o_result_dsc)
    );

    initial begin
        i_clk         = 1'b0;
        i_rst         = 1'b1;
        i_macmode     = 1'b1;
        i_blsindex    = 1'b0;
        i_done        = 1'b0;
        i_shift_value = 2'd0;
        i_dsc_act     = 8'd0;
        i_sc_act      = 128'd0;
        i_w           = 16'd0;
        i_sign        = 16'd0;

        expected_mac0 = 22'd36;
        expected_mac1 = 22'd100;

        repeat (5) @(posedge i_clk);

        @(negedge i_clk);
        i_rst = 1'b0;

        repeat (2) @(posedge i_clk);

        // SC mode, one non-zero bit-column.
        // act0~act15 = 1~16
        // all weights = +1
        // expected mac0 = 36, mac1 = 100
        @(negedge i_clk);
        i_macmode     = 1'b1;
        i_blsindex    = 1'b1;
        i_done        = 1'b1;
        i_shift_value = 2'd0;
        i_dsc_act     = 8'd0;

        i_sc_act = {
            8'd16, 8'd15, 8'd14, 8'd13,
            8'd12, 8'd11, 8'd10, 8'd9,
            8'd8,  8'd7,  8'd6,  8'd5,
            8'd4,  8'd3,  8'd2,  8'd1
        };

        i_w    = 16'hffff;
        i_sign = 16'h0000;

        @(negedge i_clk);
        i_blsindex    = 1'b0;
        i_done        = 1'b0;
        i_shift_value = 2'd0;
        i_dsc_act     = 8'd0;
        i_sc_act      = 128'd0;
        i_w           = 16'd0;
        i_sign        = 16'd0;

        repeat (12) @(posedge i_clk);
        #1;

        $display("expected mac0 = %0d, hex = 0x%h", expected_mac0, expected_mac0);
        $display("dut      mac0 = %0d, hex = 0x%h", o_result_mac0, o_result_mac0);

        $display("expected mac1 = %0d, hex = 0x%h", expected_mac1, expected_mac1);
        $display("dut      mac1 = %0d, hex = 0x%h", o_result_mac1, o_result_mac1);

        if ((o_result_mac0 === expected_mac0) &&
            (o_result_mac1 === expected_mac1))
            $display("PASS");
        else
            $display("FAIL");

        $finish;
    end


endmodule

