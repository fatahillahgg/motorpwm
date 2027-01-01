# PWM Controller Berbasis FPGA untuk Pengaturan Kecepatan Motor DC

- src/      : core (pwm_core, motor_fsm, motor_core), parameter default untuk 2 MHz
- fpga/     : wrapper DE1-SoC, 7-segment, constraint
- tb/       : testbench dan golden model
- desim/    : demo DESim (ramp dipercepat)
- librelane/: konfigurasi dan hasil ASIC Sky130
- docs/     : laporan

## Penggunaan AI
Claude (Anthropic) membantu penjelasan, golden model, testbench,
wrapper FPGA, dan konfigurasi. Hasil dijalankan dan diperiksa oleh tim.

## Cara menjalankan (dari folder utama)

    python3 tb/golden.py
    iverilog -g2012 -o g.vvp tb/tb_golden.sv src/*.sv && vvp g.vvp
    iverilog -g2012 -o t.vvp tb/tb_top.sv src/*.sv fpga/*.sv && vvp t.vvp
    librelane librelane/config.json

Untuk DESim, salin `simfpga.vpi` dari demo bawaan DESim (`demos/questa/systemverilog/counter/sim/`) ke `desim/sim/`.

## Hasil

| | FPGA (Cyclone V, core + wrapper) | ASIC (Sky130, core) |
|---|---|---|
| Clock | 50 MHz | 2 MHz |
| Ukuran | 132 ALM, 94 register | die 150 x 150 um, 579 sel |
| Fmax | 161,13 MHz | tidak dihitung |
| Daya (estimasi) | 423,62 mW | sekitar 9,6 uW (tt, 25 C, 1,8 V) |

ASIC: DRC 0, LVS lolos, antenna lolos, setup dan hold tanpa pelanggaran, max slew 0, satu pelanggaran max fanout pada buffer akar clock.

## Keterbatasan

- Jeda sebelum ganti arah bukan dead time tingkat transistor H-bridge.
- Reset mengembalikan arah ke 0 tanpa pengereman dan jeda.
- Tanpa sensor, sehingga duty 0 belum berarti motor berhenti.
