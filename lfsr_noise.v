module lfsr_noise (
    input  wire        clk,
    input  wire        rst,
    input  wire        trigger,     // 1-cycle pulse to strike the drum (resets volume to 15)
    input  wire        mode,        // 0 = White noise, 1 = Metallic noise
    input  wire [15:0] rate,        // Pitch/grit divider (0 = bright hi-hat, 80 = deep rumble)
    input  wire [15:0] decay_rate,  // Envelope speed (samples per volume step)
    output reg  signed [15:0] sample_out
);
    reg [14:0] lfsr;
    reg [15:0] div_cnt;
    reg [3:0]  vol;                 // 4-bit volume: 15 (loudest) down to 0 (silent)
    reg [15:0] env_cnt;

    wire feedback = mode ? (lfsr[0] ^ lfsr[6]) : (lfsr[0] ^ lfsr[1]);

    // Zero-multiplier scaling: shift 4-bit volume left by 10 bits (0 to 15,360)
    wire signed [15:0] amp = {2'b00, vol, 10'd0};

    always @(posedge clk) begin
        if (rst) begin
            lfsr       <= 15'h7FFF;
            div_cnt    <= 16'd0;
            vol        <= 4'd0;
            env_cnt    <= 16'd0;
            sample_out <= 16'sd0;
        end else begin
            // 1. LFSR pitch divider
            if (div_cnt >= rate) begin
                div_cnt <= 16'd0;
                lfsr    <= {feedback, lfsr[14:1]};
            end else begin
                div_cnt <= div_cnt + 16'd1;
            end

            // 2. Decay envelope controller
            if (trigger) begin
                vol     <= 4'd15;
                env_cnt <= 16'd0;
            end else if (vol > 4'd0) begin
                if (env_cnt >= decay_rate) begin
                    env_cnt <= 16'd0;
                    vol     <= vol - 4'd1;
                end else begin
                    env_cnt <= env_cnt + 16'd1;
                end
            end

            // 3. Apply signed envelope amplitude to LFSR output
            sample_out <= lfsr[0] ? amp : -amp;
        end
    end
endmodule
