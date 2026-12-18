//this is the NCO(Numerically Controlled Oscillator) module for generating a square wave output based on a tuning word input. The phase accumulator is updated on each clock cycle, and the MSB of the phase determines the output sample value.


module nco (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] tuning_word,
    output reg  signed [15:0] sample_out
);
    reg [31:0] phase;

    always @(posedge clk) begin
        if (rst) begin
            phase      <= 32'd0;
            sample_out <= 16'sd0;
        end else begin
            phase <= phase + tuning_word;
            // MSB of phase accumulator is a 50% duty-cycle square wave
            sample_out <= phase[31] ? 16'sd16000 : -16'sd16000;
        end
    end
endmodule
