`timescale 1ns/1ps
module tb;
    logic clk = 0, rst_n = 0, run = 0, dir_req = 0, dir;
    logic [6:0] target = 0, duty;

    motor_fsm #(.RAMP_TICKS(4), .DEAD_TICKS(20)) dut (.*);
    always #250 clk = ~clk;   // 2 MHz

    task cek(input int h_duty, input int h_dir, input int h_state);
        if (duty == h_duty && dir == h_dir && dut.state == h_state)
            $display("PASS  duty=%0d dir=%0d state=%0d", duty, dir, dut.state);
        else
            $display("FAIL  duty=%0d dir=%0d state=%0d (harusnya %0d %0d %0d)",
                     duty, dir, dut.state, h_duty, h_dir, h_state);
    endtask

    initial begin
        $dumpfile("fsm.vcd"); $dumpvars(0, tb);
        repeat (2) @(negedge clk);
        rst_n = 1;

        run = 1; target = 50;               // start
        repeat (300) @(negedge clk);  cek(50, 0, 2);

        target = 20;                        // turunkan
        repeat (200) @(negedge clk);  cek(20, 0, 2);

        target = 127;                       // mentok 100
        repeat (500) @(negedge clk);  cek(100, 0, 2);

        dir_req = 1;                        // ganti arah
        repeat (405) @(negedge clk);  cek(0, 0, 4);    // sedang deadtime
        repeat (600) @(negedge clk);  cek(100, 1, 2);  // jalan arah baru

        run = 0;                            // stop
        repeat (500) @(negedge clk);  cek(0, 1, 0);
        $finish;
    end
endmodule