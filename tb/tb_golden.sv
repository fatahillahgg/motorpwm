`timescale 1ns/1ps
module tb;
    logic clk = 0, rst_n = 0, run = 0, dir_req = 0, pwm, dir;
    logic [6:0] speed = 0, duty;
    int file, v_rst, v_run, v_req, v_spd, e_pwm, e_dir, e_duty, e_state;
    int n = 0, errors = 0;

    motor_core #(.RAMP_TICKS(4), .DEAD_TICKS(10)) dut (.*);
    always #250 clk = ~clk;   // 2 MHz

    initial begin
        file = $fopen("vectors.txt", "r");
        if (file == 0) $fatal(1, "vectors.txt tidak ada, jalankan golden.py dulu");

        while ($fscanf(file, "%d %d %d %d %d %d %d %d", v_rst, v_run, v_req, v_spd,
                       e_pwm, e_dir, e_duty, e_state) == 8) begin
            rst_n = v_rst; run = v_run; dir_req = v_req; speed = v_spd;
            @(posedge clk); #1;
            n++;
            if (pwm !== e_pwm || dir !== e_dir || duty !== e_duty || dut.u_fsm.state !== e_state) begin
                errors++;
                if (errors <= 5)
                    $display("BEDA clock %0d: pwm=%0d/%0d dir=%0d/%0d duty=%0d/%0d state=%0d/%0d",
                             n, pwm, e_pwm, dir, e_dir, duty, e_duty, dut.u_fsm.state, e_state);
            end
            @(negedge clk);
        end

        if (errors == 0 && n > 0) $display("PASS  %0d clock dicek, 0 beda", n);
        else                      $display("FAIL  %0d clock dicek, %0d beda", n, errors);
        $finish;
    end
endmodule
