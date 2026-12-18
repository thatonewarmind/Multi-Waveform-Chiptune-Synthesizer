`timescale 1ns/1ps
// This is a testbench for the NCO module. It generates a clock signal, applies a reset, and captures 1 second of audio samples into a text file.
module tb_synth;
    reg clk = 0;
    reg rst = 1;
    reg [31:0] tuning_word = 32'd39370534; // 440 Hz at 48 kHz
    wire signed [15:0] sample_out;

    integer fd;
    integer i;

    nco dut (
        .clk(clk),
        .rst(rst),
        .tuning_word(tuning_word),
        .sample_out(sample_out)
    );

    always #10 clk = ~clk;

    initial begin
        fd = $fopen("audio.txt", "w");
        if (fd == 0) begin
            $display("Error: could not open audio.txt");
            $finish;
        end

        // Hold reset for a few cycles
        repeat (4) @(posedge clk);
        rst = 0;

        // Capture 1 second of audio (48,000 samples)
        for (i = 0; i < 48000; i = i + 1) begin
            @(posedge clk);
            $fwrite(fd, "%0d\n", sample_out);
        end

        $fclose(fd);
        $display("Done! Wrote 48000 samples to audio.txt");
        $finish;
    end
endmodule
