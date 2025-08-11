# FIR Filter Project (Task-4)

This package contains a simple N-tap FIR filter implemented in Verilog, a testbench, and a MATLAB script to compare results.

Files:
- `fir_filter.v` : Parameterizable FIR filter (direct-form)
- `tb_fir_filter.v` : Testbench with impulse, step, and sinusoid-like tests
- `fir_filter_matlab.m` : MATLAB script to simulate same filter and plot responses
- `README.md` : This file
- `simulation_report.txt` : Summary and performance observations

Simulation (Icarus Verilog):
    iverilog -o fir_tb fir_filter.v tb_fir_filter.v
    vvp fir_tb
    gtkwave fir.vcd  # optional, view waveforms

Notes on scaling & Q-format:
- Coefficients are stored as signed integers (COEFF_WIDTH). The example uses placeholder values.
- Output scaling (right shifts) is applied in the Verilog code; adjust the shift amount according to chosen coefficient representation.
