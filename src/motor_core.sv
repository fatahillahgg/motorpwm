module motor_core #(
    parameter int STEP       = 1,          // default: 2 MHz (ASIC)
    parameter int RAMP_TICKS = 20_000,
    parameter int DEAD_TICKS = 2_000
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       run,
    input  logic       dir_req,
    input  logic [6:0] speed,
    output logic       pwm,
    output logic       dir,
    output logic [6:0] duty
);
    motor_fsm #(.RAMP_TICKS(RAMP_TICKS), .DEAD_TICKS(DEAD_TICKS)) u_fsm (
        .clk(clk), .rst_n(rst_n), .run(run), .dir_req(dir_req),
        .target(speed), .duty(duty), .dir(dir)
    );

    pwm_core #(.STEP(STEP)) u_pwm (
        .clk(clk), .rst_n(rst_n), .duty(duty), .pwm_out(pwm)
    );
endmodule
