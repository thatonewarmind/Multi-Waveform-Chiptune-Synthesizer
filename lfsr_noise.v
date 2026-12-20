module lfsr_noise (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        mode,        // 0 = White noise (taps 0,1), 1 = Metallic noise (taps 0,6)
    input  wire [15:0] rate,        // Divider period: 0 = fastest/brightest, higher = deeper/grittier
    output reg  signed [15:0] sample_out
);
    reg [14:0] lfsr;
    reg [15:0] div_cnt;

    // Feedback bit: XOR of selected taps (classic NES APU taps)
    wire feedback = mode ? (lfsr[0] ^ lfsr[6]) : (lfsr[0] ^ lfsr[1]);

    always @(posedge clk) begin
        if (rst) begin
            lfsr       <= 15'h7FFF; // Non-zero seed (prevents all-zeros lock-up)
            div_cnt    <= 16'd0;
            sample_out <= 16'sd0;
        end else begin
            // Clock divider: only shift the LFSR when div_cnt reaches rate
            if (div_cnt >= rate) begin
                div_cnt <= 16'd0;
                lfsr    <= {feedback, lfsr[14:1]}; // Logical right shift with feedback into MSB
            end else begin
                div_cnt <= div_cnt + 16'd1;
            end

            // Map LSB of LFSR to signed audio (+/- 16000 to match NCO headroom)
            if (enable)
                sample_out <= lfsr[0] ? 16'sd16000 : -16'sd16000;
            else
                sample_out <= 16'sd0;
        end
    end
endmodule
