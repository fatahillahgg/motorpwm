module pwm_core (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [6:0] duty,               // 0..100 (%)
    output logic       pwm_out
);
    logic [11:0] cnt;                      // penghitung 0..2499
    logic [11:0] thr;                      // batas ON periode ini
    logic [6:0]  duty_sat;                 // duty yang sudah dibatasi

    always_comb begin
        if (duty > 100)  duty_sat = 100;
        else             duty_sat = duty;
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            cnt <= 0;
            thr <= 0;
        end else if (cnt == 2499) begin
            cnt <= 0;
            thr <= duty_sat * 25;          // duty baru diambil di sini
        end else begin
            cnt <= cnt + 1;
        end
    end

    assign pwm_out = (cnt < thr);
endmodule
