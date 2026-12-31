`timescale 1ns/1ps
module tb;
    logic clk = 0, rst_n = 0, pwm_out;
    logic [6:0] duty = 25;
    int high;

    pwm_core dut (.*);
    always #10 clk = ~clk;

    initial begin
        $dumpfile("pwm.vcd"); $dumpvars(0, tb);
        repeat (2) @(negedge clk);
        rst_n = 1;
        repeat (2500) @(negedge clk);      // periode pertama, thr masih 0

        high = 0;
        repeat (2500) begin @(negedge clk); high += pwm_out; end
        $display("duty tetap 25      : high=%0d", high);

        high = 0;
        repeat (1000) begin @(negedge clk); high += pwm_out; end
        duty = 75;                         // diganti di tengah periode
        repeat (1500) begin @(negedge clk); high += pwm_out; end
        $display("saat diganti ke 75 : high=%0d", high);

        high = 0;
        repeat (2500) begin @(negedge clk); high += pwm_out; end
        $display("periode berikutnya : high=%0d", high);

        duty = 127;
        repeat (2500) @(negedge clk);      // tunggu berlaku
        high = 0;
        repeat (2500) begin @(negedge clk); high += pwm_out; end
        $display("duty 127           : high=%0d", high);
        $finish;
    end
endmodule