`timescale 1ns/1ps

module tb_noise;
    reg clk = 0;
    reg rst = 1;
    reg trigger = 0;
    reg mode = 0;
    reg [15:0] rate = 16'd0;
    reg [15:0] decay_rate = 16'd160;
    wire signed [15:0] sample_out;

    integer fd, i;

    lfsr_noise dut (
        .clk(clk),
        .rst(rst),
        .trigger(trigger),
        .mode(mode),
        .rate(rate),
        .decay_rate(decay_rate),
        .sample_out(sample_out)
    );

    always #10 clk = ~clk;

       // Helper task: drives inputs on negedge so they are stable for posedge
    task hit_drum(
        input        t_mode,
        input [15:0] t_rate,
        input [15:0] t_decay,
        input integer num_samples
    );
        begin
            @(negedge clk);
            mode       = t_mode;
            rate       = t_rate;
            decay_rate = t_decay;
            trigger    = 1;

            @(posedge clk);
            #1; // Wait for non-blocking outputs to update before recording
            $fwrite(fd, "%0d\n", sample_out);

            @(negedge clk);
            trigger    = 0;

            for (i = 1; i < num_samples; i = i + 1) begin
                @(posedge clk);
                #1;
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
        @(negedge clk);
        rst = 0;


        // 1. Crisp Hi-Hat (~50ms decay, 0.5s slot)
        hit_drum(0, 16'd0,  16'd160,  24000);

        // 2. Punchy Snare (~200ms decay, 0.5s slot)
        hit_drum(0, 16'd12, 16'd640,  24000);

        // 3. Crisp Hi-Hat (~50ms decay, 0.5s slot)
        hit_drum(0, 16'd0,  16'd160,  24000);

        // 4. 8-Bit Explosion (~800ms decay, 1.0s slot)
        hit_drum(0, 16'd70, 16'd2560, 48000);

        $fclose(fd);
        $display("Done! Wrote 2.5 seconds of drum hits.");
        $finish;
    end
endmodule
