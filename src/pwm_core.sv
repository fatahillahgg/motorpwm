module pwm_core #(
    parameter int STEP = 1                 // clock per 1% (2 MHz: 1, 50 MHz: 25)
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [6:0] duty,               // 0..100 (%)
    output logic       pwm_out
);
    localparam int PERIOD = 100 * STEP;    // 20 kHz
    localparam int W = $clog2(PERIOD + 1);

    logic [W-1:0] cnt;                     // penghitung 0..PERIOD-1
    logic [W-1:0] thr;                      // batas ON periode ini
    logic [6:0]  duty_sat;                 // duty yang sudah dibatasi

    always_comb begin
        if (duty > 100)  duty_sat = 100;
        else             duty_sat = duty;
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            cnt <= 0;
            thr <= 0;
        end else if (cnt == W'(PERIOD - 1)) begin
            cnt <= 0;
            thr <= W'(duty_sat * STEP);    // duty baru diambil di sini
        end else begin
            cnt <= cnt + 1;
        end
    end

    assign pwm_out = (cnt < thr);
endmodule
