`timescale 1ns/1ps

module tb_synth;
    reg clk = 0;
    reg rst = 1;
    reg [31:0] tuning_word = 32'd39370534; // A4 (440 Hz)
    reg [1:0]  wave_sel    = 2'b00;
    reg [7:0]  duty_cycle  = 8'd128;
    wire signed [15:0] sample_out;

    integer fd, i;

    nco dut (
        .clk(clk),
        .rst(rst),
        .tuning_word(tuning_word),
        .wave_sel(wave_sel),
        .duty_cycle(duty_cycle),
        .sample_out(sample_out)
    );

    always #10 clk = ~clk;

    task record_samples(input integer num_samples);
        begin
            for (i = 0; i < num_samples; i = i + 1) begin
                @(posedge clk);
                $fwrite(fd, "%0d\n", sample_out);
            end
        end
    endtask

    initial begin
        fd = $fopen("audio.txt", "w");
        if (fd == 0) begin
            $display("Error: could not open audio.txt");
            $finish;
        end

        repeat (4) @(posedge clk);
        rst = 0;

        // 1s Square (50% duty)
        wave_sel = 2'b00; duty_cycle = 8'd128;
        record_samples(48000);

        // 1s Thin Pulse (12.5% duty)
        wave_sel = 2'b00; duty_cycle = 8'd32;
        record_samples(48000);

        // 1s Sawtooth
        wave_sel = 2'b01;
        record_samples(48000);

        wave_sel = 2'b11; // Mute
        record_samples(24000); // 0.5 seconds of silence

        // 1s Triangle
        wave_sel = 2'b10;
        record_samples(48000);

        $fclose(fd);
        $display("Done! Wrote 4 seconds of audio.");
        $finish;
    end
endmodule
