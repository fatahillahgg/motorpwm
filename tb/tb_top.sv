`timescale 1ns/1ps
module tb;
    logic CLOCK_50 = 0;
    logic [9:0] SW = 0, LEDR;
    logic [3:0] KEY = 4'b1110;
    logic [6:0] HEX0, HEX1, HEX2;
    logic [1:0] GPIO_0;

    top_de1soc #(.RAMP_TICKS(4), .DEAD_TICKS(10)) dut (.*);
    always #10 CLOCK_50 = ~CLOCK_50;

    task tekan();
        KEY[1] = 0; repeat (5) @(negedge CLOCK_50);
        KEY[1] = 1; repeat (5) @(negedge CLOCK_50);
    endtask

    task cek(input int persen, input int arah);
        int high;
        repeat (6000) @(negedge CLOCK_50);
        high = 0;
        repeat (2500) begin @(negedge CLOCK_50); high += GPIO_0[0]; end
        if (high == persen * 25 && GPIO_0[1] == arah && dut.duty == persen)
            $display("PASS  duty=%0d dir=%0d pwm_high=%0d", dut.duty, GPIO_0[1], high);
        else
            $display("FAIL  duty=%0d dir=%0d pwm_high=%0d", dut.duty, GPIO_0[1], high);
    endtask

    initial begin
        repeat (5) @(negedge CLOCK_50);
        KEY = 4'b1111;
        repeat (5) @(negedge CLOCK_50);

        SW[6:0] = 40;  tekan();  cek(40, 0);    // start
        SW[6:0] = 75;            cek(75, 0);    // ubah kecepatan
        SW[8]   = 1;             cek(75, 1);    // ganti arah
        tekan();                 cek(0, 1);     // stop
        $finish;
    end
endmodule
