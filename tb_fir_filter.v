`timescale 1ns/1ps
// Testbench for fir_filter
module tb_fir_filter;
    reg clk;
    reg rst;
    reg signed [15:0] din;
    reg din_valid;
    wire signed [36:0] dout; // matches module wide output
    wire dout_valid;

    // Instantiate FIR (4 taps)
    fir_filter #(.TAPS(4), .DATA_WIDTH(16), .COEFF_WIDTH(16)) uut (
        .clk(clk),
        .rst(rst),
        .din(din),
        .din_valid(din_valid),
        .dout(dout),
        .dout_valid(dout_valid)
    );

    // Clock
    initial clk = 0;
    always #5 clk = ~clk; // 100 MHz-ish for simulation time units

    integer i;
    initial begin
        // Dump waves
        $dumpfile("fir.vcd");
        $dumpvars(0, tb_fir_filter);

        // Reset
        rst = 1;
        din = 0;
        din_valid = 0;
        #20;
        rst = 0;
        #10;

        // Test 1: impulse response (1 followed by zeros)
        $display("---- Impulse response ----");
        din = 16'sd32767; din_valid = 1; // large positive impulse
        #10;
        din_valid = 0; din = 0;
        for (i = 0; i < 10; i = i + 1) begin
            #10;
        end

        // Test 2: step response (all ones)
        $display("---- Step response ----");
        for (i = 0; i < 8; i = i + 1) begin
            din = 16'sd1000; din_valid = 1;
            #10;
        end
        din_valid = 0;
        for (i = 0; i < 8; i = i + 1) #10;

        // Test 3: sinusoid-like input (discrete samples from a small sine)
        $display("---- Sinusoid-like input ----");
        reg signed [15:0] samples [0:15];
        samples[0] = 0; samples[1] = 1000; samples[2] = 2000; samples[3] = 3000;
        samples[4] = 2000; samples[5] = 1000; samples[6] = 0; samples[7] = -1000;
        samples[8] = -2000; samples[9] = -3000; samples[10] = -2000; samples[11] = -1000;
        samples[12] = 0; samples[13] = 1000; samples[14] = 2000; samples[15] = 3000;
        for (i = 0; i < 16; i = i + 1) begin
            din = samples[i];
            din_valid = 1;
            #10;
        end
        din_valid = 0;
        #50;
        $finish;
    end

    // Display outputs when valid
    always @(posedge clk) begin
        if (dout_valid) begin
            $display("Time=%0t dout=%0d", $time, dout);
        end
    end
endmodule
