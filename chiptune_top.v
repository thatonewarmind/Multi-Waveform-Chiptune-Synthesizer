module chiptune_top (
    input  wire clk,
    input  wire rst,
    output wire signed [15:0] sample_out
);
    // Tempo: 12,000 samples @ 48 kHz = 0.25s per step (120 BPM)
    localparam STEP_SAMPLES = 16'd12000;

    // Lead Notes (Octave 4 & 5)
    localparam NOTE_C4 = 32'd23409849;
    localparam NOTE_E4 = 32'd29494557;
    localparam NOTE_G4 = 32'd35075156;
    localparam NOTE_A4 = 32'd39370534;
    localparam NOTE_C5 = 32'd46819698;
    localparam NOTE_D5 = 32'd52553365;
    localparam NOTE_E5 = 32'd58989114;

    // Bass Notes (Octave 2 & 3)
    localparam NOTE_C3 = 32'd11704924; // 130.81 Hz
    localparam NOTE_A2 = 32'd9842633;  // 110.00 Hz
    localparam NOTE_G2 = 32'd8768789;  //  98.00 Hz

    reg [15:0] step_cnt;
    reg [3:0]  step_idx;

    // 1. Shared Master Step Timer
    always @(posedge clk) begin
        if (rst) begin
            step_cnt <= 16'd0;
            step_idx <= 4'd0;
        end else begin
            if (step_cnt >= STEP_SAMPLES - 1) begin
                step_cnt <= 16'd0;
                step_idx <= step_idx + 4'd1;
            end else begin
                step_cnt <= step_cnt + 16'd1;
            end
        end
    end

    // 2. Lead Channel ROM (12.5% Pulse)
    reg [31:0] lead_tune;
    reg [1:0]  lead_wave;
    always @(*) begin
        case (step_idx)
            4'd0:  begin lead_tune = NOTE_C4; lead_wave = 2'b00; end
            4'd1:  begin lead_tune = NOTE_E4; lead_wave = 2'b00; end
            4'd2:  begin lead_tune = NOTE_G4; lead_wave = 2'b00; end
            4'd3:  begin lead_tune = NOTE_C5; lead_wave = 2'b00; end
            4'd4:  begin lead_tune = NOTE_E5; lead_wave = 2'b00; end
            4'd5:  begin lead_tune = NOTE_D5; lead_wave = 2'b00; end
            4'd6:  begin lead_tune = NOTE_C5; lead_wave = 2'b00; end
            4'd7:  begin lead_tune = 32'd0;   lead_wave = 2'b11; end // Rest
            4'd8:  begin lead_tune = NOTE_A4; lead_wave = 2'b00; end
            4'd9:  begin lead_tune = NOTE_C5; lead_wave = 2'b00; end
            4'd10: begin lead_tune = NOTE_E5; lead_wave = 2'b00; end
            4'd11: begin lead_tune = NOTE_D5; lead_wave = 2'b00; end
            4'd12: begin lead_tune = NOTE_C5; lead_wave = 2'b00; end
            4'd13: begin lead_tune = NOTE_G4; lead_wave = 2'b00; end
            4'd14: begin lead_tune = NOTE_E4; lead_wave = 2'b00; end
            4'd15: begin lead_tune = 32'd0;   lead_wave = 2'b11; end // Rest
        endcase
    end

    // 3. Bass Channel ROM (Triangle Wave: C3 -> A2 -> G2)
    reg [31:0] bass_tune;
    always @(*) begin
        if (step_idx < 4'd8)
            bass_tune = NOTE_C3;
        else if (step_idx < 4'd12)
            bass_tune = NOTE_A2;
        else
            bass_tune = NOTE_G2;
    end

    // 4. Drum Pattern (1-cycle trigger at the start of every step)
    wire drum_trig = (step_cnt == 16'd0);
    reg [15:0] drum_rate;
    reg [15:0] drum_decay;
    always @(*) begin
        case (step_idx[1:0])
            2'd0: begin drum_rate = 16'd60; drum_decay = 16'd200; end // Low thump (Kick)
            2'd2: begin drum_rate = 16'd12; drum_decay = 16'd640; end // Punchy Snare
            default: begin drum_rate = 16'd0; drum_decay = 16'd120; end // Crisp Hi-Hat
        endcase
    end

    // 5. Instantiate All 3 Hardware Channels
    wire signed [15:0] lead_out, bass_out, drum_out;

    nco ch_lead (
        .clk(clk), .rst(rst),
        .tuning_word(lead_tune), .wave_sel(lead_wave), .duty_cycle(8'd32),
        .sample_out(lead_out)
    );

    nco ch_bass (
        .clk(clk), .rst(rst),
        .tuning_word(bass_tune), .wave_sel(2'b10), .duty_cycle(8'd128),
        .sample_out(bass_out)
    );

    lfsr_noise ch_drum (
        .clk(clk), .rst(rst),
        .trigger(drum_trig), .mode(1'b0),
        .rate(drum_rate), .decay_rate(drum_decay),
        .sample_out(drum_out)
    );

    // 6. Sign-Extended 3-Channel Mixer (Zero Overflow)
    wire signed [17:0] mix_sum = {{2{lead_out[15]}}, lead_out} +
                                 {{2{bass_out[15]}}, bass_out} +
                                 {{2{drum_out[15]}}, drum_out};

    assign sample_out = mix_sum >>> 1;
endmodule
