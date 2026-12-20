`timescale 1ns/1ps

module tb_noise;
    reg clk = 0;
    reg rst = 1;
    reg enable = 1;
    reg mode = 0;
    reg [15:0] rate = 16'd0;
    wire signed [15:0] sample_out;

    integer fd, i;

    lfsr_noise dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .mode(mode),
        .rate(rate),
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

        // 1s Bright White Noise (Hi-hat / TV static)
        mode = 0; rate = 16'd0;
        record_samples(48000);

        // 1s Mid Gritty Noise (Snare drum texture)
        mode = 0; rate = 16'd15;
        record_samples(48000);

        // 1s Deep Crunchy Noise (8-bit explosion / rumble)
        mode = 0; rate = 16'd80;
        record_samples(48000);

        // 1s Metallic Noise (Classic NES sci-fi / robotic buzz)
        mode = 1; rate = 16'd10;
        record_samples(48000);

        $fclose(fd);
        $display("Done! Wrote 4 seconds of noise audio.");
        $finish;
    end
endmodule

