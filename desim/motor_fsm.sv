module motor_fsm #(
    parameter int RAMP_TICKS = 20_000,     // 10 ms pada 2 MHz
    parameter int DEAD_TICKS = 2_000       // 1 ms
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       run,                // 1 = jalan, 0 = stop
    input  logic       dir_req,            // arah yang diminta
    input  logic [6:0] target,             // kecepatan yang diminta
    output logic [6:0] duty,               // ke pwm_core
    output logic       dir                 // arah yang sedang dipakai
);
    typedef enum logic [2:0] {IDLE, RAMP, RUN, BRAKE, DEADTIME} state_t;
    state_t state;

    localparam int TW = $clog2(RAMP_TICKS > DEAD_TICKS ? RAMP_TICKS : DEAD_TICKS);
    logic [TW-1:0] timer;
    logic [6:0]  tgt;                      // target yang sudah dibatasi
    logic        stop_req;                 // harus mengerem?

    always_comb begin
        if (target > 100)  tgt = 100;
        else               tgt = target;
    end

    assign stop_req = !run || (dir_req != dir);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            timer <= 0;
            duty  <= 0;
            dir   <= 0;
        end else begin
            case (state)
                IDLE: begin                        // diam
                    timer <= 0;
                    if (run && tgt != 0) begin
                        if (dir_req != dir)  state <= DEADTIME;
                        else                 state <= RAMP;
                    end
                end

                RAMP: begin                        // duty menuju target
                    if (stop_req) begin
                        state <= BRAKE;
                        timer <= 0;
                    end else if (duty == tgt) begin
                        state <= RUN;
                        timer <= 0;
                    end else if (timer == TW'(RAMP_TICKS - 1)) begin
                        timer <= 0;
                        if (duty < tgt)   duty <= duty + 1;
                        else              duty <= duty - 1;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                RUN: begin                         // duty tetap
                    if (stop_req)         state <= BRAKE;
                    else if (duty != tgt) state <= RAMP;
                end

                BRAKE: begin                       // turun pelan sampai 0
                    if (!stop_req) begin
                        state <= RAMP;
                        timer <= 0;
                    end else if (duty == 0) begin
                        timer <= 0;
                        if (dir_req != dir)  state <= DEADTIME;
                        else                 state <= IDLE;
                    end else if (timer == TW'(RAMP_TICKS - 1)) begin
                        timer <= 0;
                        duty  <= duty - 1;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                DEADTIME: begin                    // jeda, lalu ganti arah
                    if (timer == TW'(DEAD_TICKS - 1)) begin
                        dir   <= dir_req;
                        state <= IDLE;
                        timer <= 0;
                    end else begin
                        timer <= timer + 1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
