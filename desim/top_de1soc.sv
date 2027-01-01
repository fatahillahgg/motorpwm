// SW[6:0] kecepatan, SW[8] arah, KEY[1] start/stop, KEY[0] reset
/* verilator lint_off UNUSEDSIGNAL */   // KEY[3:2], SW[7], SW[9] memang tidak dipakai
module top_de1soc #(
    parameter int STEP       = 25,         // CLOCK_50 = 50 MHz
    parameter int RAMP_TICKS = 500_000,
    parameter int DEAD_TICKS = 50_000
) (
    input  logic       CLOCK_50,
    input  logic [9:0] SW,
    input  logic [3:0] KEY,                 // 0 saat ditekan
    output logic [9:0] LEDR,
    output logic [6:0] HEX0, HEX1, HEX2,    // duty: satuan, puluhan, ratusan
    output logic [1:0] GPIO_0               // [0] = PWM, [1] = DIR
);
    // 1. samakan input dengan clock
    logic [9:0] sw1, sw;
    logic       rst1, rst_n;
    logic       key1, key2, key3;

    always_ff @(posedge CLOCK_50) begin
        sw1  <= SW;      sw    <= sw1;
        rst1 <= KEY[0];  rst_n <= rst1;
        key1 <= KEY[1];  key2  <= key1;  key3 <= key2;
    end

    // 2. tiap tombol ditekan (1 -> 0), run dibalik
    logic run;
    always_ff @(posedge CLOCK_50) begin
        if (!rst_n)             run <= 0;
        else if (key3 && !key2) run <= !run;
    end

    // 3. inti desain
    logic       pwm, dir;
    logic [6:0] duty;

    motor_core #(.STEP(STEP), .RAMP_TICKS(RAMP_TICKS), .DEAD_TICKS(DEAD_TICKS)) u_core (
        .clk(CLOCK_50), .rst_n(rst_n), .run(run), .dir_req(sw[8]),
        .speed(sw[6:0]), .pwm(pwm), .dir(dir), .duty(duty)
    );

    // 4. output
    assign GPIO_0 = {dir, pwm};
    assign LEDR   = {run, 7'b0, dir, pwm};

    seg7 h0 (.angka(4'(duty % 7'd10)),          .hex(HEX0));
    seg7 h1 (.angka(4'((duty / 7'd10) % 7'd10)), .hex(HEX1));
    seg7 h2 (.angka(4'(duty / 7'd100)),        .hex(HEX2));
endmodule
