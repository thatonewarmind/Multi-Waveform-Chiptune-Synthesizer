`timescale 1ns/1ps

module tb_seq;
    reg clk = 0;
    reg rst = 1;

    wire [31:0] tuning_word;
    wire [1:0]  wave_sel;
    wire [7:0]  duty_cycle;
    wire signed [15:0] sample_out;

    integer fd, i;

    sequencer seq_inst (
        .clk(clk),
        .rst(rst),
        .tuning_word(tuning_word),
        .wave_sel(wave_sel),
        .duty_cycle(duty_cycle)
    );

    nco nco_inst (
        .clk(clk),
        .rst(rst),
        .tuning_word(tuning_word),
        .wave_sel(wave_sel),
        .duty_cycle(duty_cycle),
        .sample_out(sample_out)
    );

    always #10 clk = ~clk;

    initial begin
        fd = $fopen("audio.txt", "w");
        if (fd == 0) begin
            $display("Error: could not open audio.txt");
            $finish;
        end

        repeat (4) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Record 4 seconds (16 steps * 12,000 samples = 192,000 samples)
        for (i = 0; i < 192000; i = i + 1) begin
            @(posedge clk);
            #1;
            $fwrite(fd, "%0d\n", sample_out);
        end

        $fclose(fd);
        $display("Done! Wrote 4 seconds of sequenced melody.");
        $finish;
    end
endmodule
