# SC_DSC_MACS

`SC_DSC_MACS` is an open-source Verilog implementation of a dual-mode bit-serial multiply-accumulate datapath for FPGA-based lightweight CNN acceleration. It supports both standard convolution (SC) and depthwise separable convolution (DSC) computation patterns through a unified top-level wrapper.

The design is intended for lightweight CNNs such as MobileNetV2-like networks, where SC layers provide sufficient input-channel parallelism, while DSC layers suffer from low utilization under conventional input-channel-parallel bit-serial MAC mappings.

## Overview

This repository provides a reconfigurable bit-serial MAC datapath with two operating modes:

- **SC mode**: processes sixteen signed 8-bit activations as two independent 8-lane bit-serial MAC groups.
- **DSC mode**: processes one signed 8-bit activation and one sign-magnitude encoded depthwise weight by expanding the activation into shifted partial activation vectors.

The core idea is to reuse two 8-lane BSMAC banks for both SC and DSC execution:

- In **SC mode**, the two BSMAC banks operate as two independent 8-lane MAC units.
- In **DSC mode**, the two BSMAC banks cooperatively compute one depthwise multiplication result by processing different shifted activation segments and stitching the final result.

## Repository Structure

```text
SC_DSC_MACS_open_source/
├── SC_DSC_MACS.v                  # Top-level dual-mode SC/DSC wrapper
├── BSMAC_0.v                      # Lower 8-lane bit-serial MAC bank
├── BSMAC_1.v                      # Upper 8-lane bit-serial MAC bank
├── SMM_0.v                        # Two-lane sign-magnitude micro-block for BSMAC_0
├── SMM_1.v                        # Two-lane sign-magnitude micro-block for BSMAC_1
├── Dsc_Act_Shift.v                # DSC activation shift/expansion logic
├── LUT_5I_2O.v                    # Activation transform LUT for sign/magnitude operation
├── LUT_4I_2O_SM.v                 # Sign-magnitude compensation LUT
├── adder_8x1b.v                   # 8-input 1-bit population-count adder
├── SC_DSC_MACS_sc_mode_tb.v       # SC-mode simulation testbench
├── SC_DSC_MACS_dsc_mode_tb.v      # DSC-mode self-checking simulation testbench
└── README.md
