`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Yuanmiao Lin
//
// Create Date: 2026/05/09
// Design Name: SC/DSC Bit-Serial MAC Array Verification
// Module Name: SC_DSC_MACS_dsc_mode_tb
// Project Name: SC_DSC_MACS
// Target Devices: Simulation only
// Tool Versions: Vivado-compatible Verilog testbench
// Description:
//     Self-checking DSC-mode testbench. It applies batches of signed 8-bit
//     DSC activations and sign-magnitude encoded weights, then compares the
//     final o_result_dsc value with a behavioral multiply-accumulate model.
//
// Test Rules:
//     i_macmode is 0, i_shift_value is 0, i_blsindex is asserted for valid
//     samples, and i_done is asserted with the final sample in each batch.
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
module SC_DSC_MACS_dsc_mode_tb();
    parameter Activation_Data_width = 8;
    parameter vector_width = 8;
    parameter STREAM_LEN = 9;
    parameter BATCH_NUM  = 3;
    parameter TOTAL_NUM  = STREAM_LEN * BATCH_NUM;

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

    reg [7:0] act_mem  [0:TOTAL_NUM-1];
    reg [6:0] mag_mem  [0:TOTAL_NUM-1];
    reg       sign_mem [0:TOTAL_NUM-1];

    integer batch_idx;
    integer sample_idx;
    integer global_idx;

    reg signed [21:0] expected_sum;
    reg signed [21:0] product_now;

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

    function signed [21:0] ref_product;
        input [7:0] act_in;
        input [6:0] mag_in;
        input       sign_in;

        reg signed [21:0] act_s;
        reg signed [21:0] weight_s;
        begin
            act_s = {{14{act_in[7]}}, act_in};

            if (sign_in)
                weight_s = -{15'd0, mag_in};
            else
                weight_s =  {15'd0, mag_in};

            ref_product = act_s * weight_s;
        end
    endfunction

    task drive_one_sample;
        input integer n;
        input       is_last;

        reg [7:0] mag_byte;
        begin
            mag_byte = {1'b0, mag_mem[n]};

            @(negedge i_clk);
            i_macmode     = 1'b0;
            i_blsindex    = 1'b1;
            i_done        = is_last;
            i_shift_value = 2'd0;

            i_dsc_act = act_mem[n];
            i_sc_act  = 128'd0;

            i_w    = {mag_byte, mag_byte};
            i_sign = {16{sign_mem[n]}};

            product_now  = ref_product(act_mem[n], mag_mem[n], sign_mem[n]);
            expected_sum = expected_sum + product_now;

            @(posedge i_clk);
            #1;

            $display("sample=%0d act=%0d sign=%0d mag=%0d weight=%0d product=%0d acc=%0d i_w=%h i_sign=%h",
                     n,
                     $signed(act_mem[n]),
                     sign_mem[n],
                     mag_mem[n],
                     sign_mem[n] ? -$signed({1'b0, mag_mem[n]}) : $signed({1'b0, mag_mem[n]}),
                     product_now,
                     expected_sum,
                     i_w,
                     i_sign);
        end
    endtask

    task run_one_batch;
        input integer b;
        begin
            expected_sum = 22'sd0;

            for (sample_idx = 0; sample_idx < STREAM_LEN; sample_idx = sample_idx + 1) begin
                global_idx = b * STREAM_LEN + sample_idx;
                drive_one_sample(global_idx, sample_idx == STREAM_LEN-1);
            end

            @(negedge i_clk);
            i_blsindex = 1'b0;
            i_done     = 1'b0;
            i_dsc_act  = 8'd0;
            i_sc_act   = 128'd0;
            i_w        = 16'd0;
            i_sign     = 16'd0;

            repeat (10) @(posedge i_clk);
            #1;

            $display("--------------------------------------------------");
            $display("batch %0d expected o_result_dsc = %0d, hex = 0x%h",
                     b, expected_sum, expected_sum[21:0]);
            $display("batch %0d dut      o_result_dsc = %0d, hex = 0x%h",
                     b, $signed(o_result_dsc), o_result_dsc);

            if (o_result_dsc === expected_sum[21:0])
                $display("batch %0d PASS", b);
            else
                $display("batch %0d FAIL", b);

            $display("--------------------------------------------------");
        end
    endtask

    initial begin
        act_mem[0]  = 8'sd12;   mag_mem[0]  = 7'd5;   sign_mem[0]  = 1'b0;
        act_mem[1]  = -8'sd7;   mag_mem[1]  = 7'd9;   sign_mem[1]  = 1'b1;
        act_mem[2]  = 8'sd25;   mag_mem[2]  = 7'd12;  sign_mem[2]  = 1'b0;
        act_mem[3]  = -8'sd32;  mag_mem[3]  = 7'd3;   sign_mem[3]  = 1'b1;
        act_mem[4]  = 8'sd64;   mag_mem[4]  = 7'd31;  sign_mem[4]  = 1'b0;
        act_mem[5]  = -8'sd45;  mag_mem[5]  = 7'd17;  sign_mem[5]  = 1'b1;
        act_mem[6]  = 8'sd3;    mag_mem[6]  = 7'd64;  sign_mem[6]  = 1'b0;
        act_mem[7]  = 8'sd100;  mag_mem[7]  = 7'd2;   sign_mem[7]  = 1'b1;
        act_mem[8]  = -8'sd64;  mag_mem[8]  = 7'd1;   sign_mem[8]  = 1'b0;

        act_mem[9]  = -8'sd12;  mag_mem[9]  = 7'd6;   sign_mem[9]  = 1'b1;
        act_mem[10] = 8'sd7;    mag_mem[10] = 7'd10;  sign_mem[10] = 1'b0;
        act_mem[11] = -8'sd25;  mag_mem[11] = 7'd5;   sign_mem[11] = 1'b1;
        act_mem[12] = 8'sd32;   mag_mem[12] = 7'd8;   sign_mem[12] = 1'b0;
        act_mem[13] = -8'sd64;  mag_mem[13] = 7'd2;   sign_mem[13] = 1'b1;
        act_mem[14] = 8'sd45;   mag_mem[14] = 7'd15;  sign_mem[14] = 1'b0;
        act_mem[15] = -8'sd3;   mag_mem[15] = 7'd20;  sign_mem[15] = 1'b1;
        act_mem[16] = -8'sd100; mag_mem[16] = 7'd3;   sign_mem[16] = 1'b1;
        act_mem[17] = 8'sd80;   mag_mem[17] = 7'd7;   sign_mem[17] = 1'b0;

        act_mem[18] = 8'sd1;    mag_mem[18] = 7'd127; sign_mem[18] = 1'b0;
        act_mem[19] = -8'sd1;   mag_mem[19] = 7'd127; sign_mem[19] = 1'b0;
        act_mem[20] = 8'sd127;  mag_mem[20] = 7'd1;   sign_mem[20] = 1'b1;
        act_mem[21] = 8'h80;    mag_mem[21] = 7'd1;   sign_mem[21] = 1'b0;
        act_mem[22] = 8'sd50;   mag_mem[22] = 7'd50;  sign_mem[22] = 1'b1;
        act_mem[23] = -8'sd50;  mag_mem[23] = 7'd50;  sign_mem[23] = 1'b0;
        act_mem[24] = 8'sd0;    mag_mem[24] = 7'd99;  sign_mem[24] = 1'b1;
        act_mem[25] = 8'sd33;   mag_mem[25] = 7'd4;   sign_mem[25] = 1'b1;
        act_mem[26] = -8'sd33;  mag_mem[26] = 7'd4;   sign_mem[26] = 1'b0;

        i_clk         = 1'b0;
        i_rst         = 1'b1;
        i_macmode     = 1'b0;
        i_blsindex    = 1'b0;
        i_done        = 1'b0;
        i_shift_value = 2'd0;
        i_dsc_act     = 8'd0;
        i_sc_act      = 128'd0;
        i_w           = 16'd0;
        i_sign        = 16'd0;
        expected_sum  = 22'sd0;
        product_now   = 22'sd0;

        repeat (5) @(posedge i_clk);
        @(negedge i_clk);
        i_rst = 1'b0;

        for (batch_idx = 0; batch_idx < BATCH_NUM; batch_idx = batch_idx + 1) begin
            run_one_batch(batch_idx);
        end

        $finish;
    end


endmodule