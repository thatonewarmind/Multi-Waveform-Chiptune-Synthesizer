`timescale 1ns/1ps

module tb_top;
    reg clk = 0;
    reg rst = 1;
    wire signed [15:0] sample_out;

    integer fd, i;

    chiptune_top dut (
        .clk(clk),
        .rst(rst),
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

        // Record 8 seconds (2 full 16-step loops = 384,000 samples)
        for (i = 0; i < 384000; i = i + 1) begin
            @(posedge clk);
            #1;
            $fwrite(fd, "%0d\n", sample_out);
        end

        $fclose(fd);
        $display("Done! Wrote 8 seconds of full 3-channel chiptune.");
        $finish;
    end
endmodule
