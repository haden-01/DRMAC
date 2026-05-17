# SC_DSC_MACS

SC_DSC_MACS is a Verilog implementation of a bit-serial multiply-accumulate datapath with two operating modes:

- DSC mode: one signed 8-bit activation is expanded internally and multiplied by sign-magnitude encoded weights. The final result is `o_result_dsc`.
- SC mode: sixteen signed 8-bit activations are processed as two 8-lane MAC groups. The final results are `o_result_mac0` and `o_result_mac1`.

Author: Yuanmiao Lin

## File List

- `SC_DSC_MACS.v`: top-level SC/DSC wrapper and input-control alignment.
- `BSMAC_0.v`: lower 8-lane bit-serial MAC bank.
- `BSMAC_1.v`: upper 8-lane bit-serial MAC bank.
- `SMM_0.v`: two-lane sign-magnitude micro-block for `BSMAC_0`.
- `SMM_1.v`: two-lane sign-magnitude micro-block for `BSMAC_1`.
- `Dsc_Act_Shift.v`: DSC activation expansion logic.
- `LUT_5I_2O.v`: activation bit transform helper LUT.
- `LUT_4I_2O_SM.v`: sign-magnitude compensation helper LUT.
- `adder_8x1b.v`: 8-bit population-count helper.
- `SC_DSC_MACS_dsc_mode_tb.v`: DSC-mode self-checking testbench.
- `SC_DSC_MACS_sc_mode_tb.v`: SC-mode testbench.

## Top-Level Input Rules

All data and control signals that belong to one input sample or one bit-column should be applied in the same clock cycle.

`i_macmode` selects the operating mode:

- `0`: DSC mode.
- `1`: SC mode.

Keep `i_macmode` stable during one operation window. Change it only after the current pipeline has been drained.

## DSC Mode

Use `i_macmode = 0`.

- `i_dsc_act` is the only activation input used by the datapath.
- `i_sc_act` is ignored in the DSC use model and may be tied to zero.
- `i_w[7:0]` and `i_w[15:8]` carry mirrored weight fields for the lower and upper MAC banks.
- When the lower 7 bits encode the magnitude, `i_w[7]` and `i_w[15]` should be zero.
- `i_sign` usually contains a replicated sign bit for the sign-magnitude encoded DSC weight.
- `i_shift_value` is normally zero.
- Assert `i_blsindex` for valid input samples.
- Assert `i_done` with the last input sample. `SC_DSC_MACS.v` delays it internally to match the accumulator output stage.

The reference DSC math is:

```text
weight = sign ? -magnitude : magnitude
o_result_dsc = sum(i_dsc_act * weight)
```

## SC Mode

Use `i_macmode = 1`.

`i_sc_act` packs sixteen signed 8-bit activations:

```text
i_sc_act[7:0]       = act0
i_sc_act[15:8]      = act1
...
i_sc_act[127:120]   = act15
```

`act0` through `act7` contribute to `o_result_mac0`. `act8` through `act15` contribute to `o_result_mac1`.

Weights are sign-magnitude encoded and supplied by bit-column:

```text
i_w[k]    = magnitude[k][column_index]
i_sign[k] = sign[k]
```

For each nonzero magnitude bit-column:

- Set `i_shift_value` to the bit-column index.
- Set `i_w` to the 16-lane bit-column.
- Set `i_sign` to the 16 sign bits.
- Assert `i_blsindex`.

All-zero columns may be skipped. Assert `i_done` with the last nonzero bit-column.

The reference SC math is:

```text
weight[k] = sign[k] ? -magnitude[k] : magnitude[k]

o_result_mac0 = sum(act[k] * weight[k]) for k = 0..7
o_result_mac1 = sum(act[k] * weight[k]) for k = 8..15
```

## Simulation

Add all RTL files and one testbench file to a Verilog simulation project.

For DSC mode, use:

```text
SC_DSC_MACS_dsc_mode_tb.v
```

For SC mode, use:

```text
SC_DSC_MACS_sc_mode_tb.v
```
