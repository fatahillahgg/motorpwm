// Penghubung DESim -> top_de1soc. Ramp dipercepat untuk simulasi.
module Top (
    input  logic        CLOCK_50,
    input  logic [3:0]  KEY,
    input  logic [9:0]  SW,
    output logic [9:0]  LEDR,
    output logic [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    inout  wire  [31:0] GPIO
);
    logic [3:0] awal = 0;   // reset otomatis di awal simulasi
    always_ff @(posedge CLOCK_50) if (awal != 15) awal <= awal + 1;

    top_de1soc #(.RAMP_TICKS(1_000), .DEAD_TICKS(10_000)) u (
        .CLOCK_50(CLOCK_50), .SW(SW), .KEY({KEY[3:1], KEY[0] & (awal == 15)}), .LEDR(LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .GPIO_0(GPIO[1:0])
    );
    assign {HEX3, HEX4, HEX5} = '1;     // tidak dipakai: mati
endmodule
