module sequencer (
    input  wire        clk,
    input  wire        rst,
    output reg  [31:0] tuning_word,
    output reg  [1:0]  wave_sel,
    output reg  [7:0]  duty_cycle
);
    // Tempo: 12,000 samples @ 48 kHz = 0.25s per step (120 BPM)
    localparam STEP_SAMPLES = 16'd12000;

    // Pre-calculated DDS tuning words (f_s = 48,000 Hz)
    localparam NOTE_C4 = 32'd23409849; // 261.63 Hz
    localparam NOTE_E4 = 32'd29494557; // 329.63 Hz
    localparam NOTE_G4 = 32'd35075156; // 392.00 Hz
    localparam NOTE_A4 = 32'd39370534; // 440.00 Hz
    localparam NOTE_C5 = 32'd46819698; // 523.25 Hz
    localparam NOTE_D5 = 32'd52553365; // 587.33 Hz
    localparam NOTE_E5 = 32'd58989114; // 659.26 Hz

    reg [15:0] step_cnt;
    reg [3:0]  step_idx; // 16-step sequence (0 to 15)

    // 1. Sequential Step Timer
    always @(posedge clk) begin
        if (rst) begin
            step_cnt <= 16'd0;
            step_idx <= 4'd0;
        end else begin
            if (step_cnt >= STEP_SAMPLES - 1) begin
                step_cnt <= 16'd0;
                step_idx <= step_idx + 4'd1; // Wraps naturally 15 -> 0
            end else begin
                step_cnt <= step_cnt + 16'd1;
            end
        end
    end

    // 2. Combinational Note ROM (16-step chiptune arpeggio with rests)
    always @(*) begin
        duty_cycle = 8'd32; // 12.5% NES-style thin pulse
        case (step_idx)
            4'd0:  begin tuning_word = NOTE_C4; wave_sel = 2'b00; end
            4'd1:  begin tuning_word = NOTE_E4; wave_sel = 2'b00; end
            4'd2:  begin tuning_word = NOTE_G4; wave_sel = 2'b00; end
            4'd3:  begin tuning_word = NOTE_C5; wave_sel = 2'b00; end
            4'd4:  begin tuning_word = NOTE_E5; wave_sel = 2'b00; end
            4'd5:  begin tuning_word = NOTE_D5; wave_sel = 2'b00; end
            4'd6:  begin tuning_word = NOTE_C5; wave_sel = 2'b00; end
            4'd7:  begin tuning_word = 32'd0;   wave_sel = 2'b11; end // Rest (Mute)

            4'd8:  begin tuning_word = NOTE_A4; wave_sel = 2'b00; end
            4'd9:  begin tuning_word = NOTE_C5; wave_sel = 2'b00; end
            4'd10: begin tuning_word = NOTE_E5; wave_sel = 2'b00; end
            4'd11: begin tuning_word = NOTE_D5; wave_sel = 2'b00; end
            4'd12: begin tuning_word = NOTE_C5; wave_sel = 2'b00; end
            4'd13: begin tuning_word = NOTE_G4; wave_sel = 2'b00; end
            4'd14: begin tuning_word = NOTE_E4; wave_sel = 2'b00; end
            4'd15: begin tuning_word = 32'd0;   wave_sel = 2'b11; end // Rest (Mute)
        endcase
    end
endmodule
