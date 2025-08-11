//=====================================================
// FIR Filter (Direct Form, N-tap)
// - Parameterizable number of taps and data/coefficient widths
// - Implements multiply-accumulate with shift-register delay line
// - Synchronous operation with valid output one cycle after input (pipeline-free simple implementation)
//=====================================================
module fir_filter #(
    parameter TAPS = 4,
    parameter DATA_WIDTH = 16,     // input data width (signed)
    parameter COEFF_WIDTH = 16     // coefficient width (signed, Q-format assumed)
)(
    input clk,
    input rst,
    input signed [DATA_WIDTH-1:0] din,
    input din_valid,
    output reg signed [DATA_WIDTH+COEFF_WIDTH+4:0] dout, // wide accumulator
    output reg dout_valid
);
    // Internal shift register for samples
    reg signed [DATA_WIDTH-1:0] shift_reg [0:TAPS-1];
    // Coefficients (set in testbench or via params)
    // For simplicity, coeffs are provided via localparams here; can be modified.
    // Example coefficients in Q1.(COEFF_WIDTH-1) format (scaled by 2^(COEFF_WIDTH-1))
    // Users can change these values in the module instantiation or edit locally.
    reg signed [COEFF_WIDTH-1:0] coeffs [0:TAPS-1];

    integer i;
    // Initialize coeffs to default (simple low-pass symmetric 4-tap)
    initial begin
        // Example: h = [0.25, 0.25, 0.25, 0.25] scaled by 2^(COEFF_WIDTH-4) approx
        coeffs[0] = 16'sh2000; // 0.25 in Q4 (for example)
        coeffs[1] = 16'sh2000;
        coeffs[2] = 16'sh2000;
        coeffs[3] = 16'sh2000;
        // For different responses, override these in testbench using force or by editing.
    end

    // On reset, clear shift_reg and outputs
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < TAPS; i = i + 1) shift_reg[i] <= 0;
            dout <= 0;
            dout_valid <= 0;
        end else begin
            if (din_valid) begin
                // shift samples
                for (i = TAPS-1; i > 0; i = i - 1) begin
                    shift_reg[i] <= shift_reg[i-1];
                end
                shift_reg[0] <= din;
                // compute MAC combinationally and register output next cycle
                // We'll compute now and present output next cycle for simplicity
                // compute accumulator
                // Use a temporary signed accumulator wide enough
                integer j;
                reg signed [DATA_WIDTH+COEFF_WIDTH+8:0] acc;
                acc = 0;
                for (j = 0; j < TAPS; j = j + 1) begin
                    acc = acc + shift_reg[j] * coeffs[j];
                end
                // register output
                dout <= acc >>> (COEFF_WIDTH-1); // adjust scaling depending on coefficient Q-format; user may change
                dout_valid <= 1;
            end else begin
                dout_valid <= 0;
            end
        end
    end
endmodule
