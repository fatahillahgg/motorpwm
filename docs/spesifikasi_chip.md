# Spesifikasi Chip: PWM Controller Motor DC

Clock FPGA 50 MHz, clock ASIC 2 MHz, keluaran PWM 20 kHz.

## 1. FPGA (Quartus Prime 25.1 Lite)
| Parameter | Nilai | Keterangan |
|---|---|---|
| Chip | Cyclone V 5CSEMA5F31C6 | board DE1-SoC |
| Logika (ALM) | 132 / 32.070 (<1%) | |
| Register | 94 | flip-flop |
| Pin | 48 / 457 (11%) | SW, KEY, LED, HEX, GPIO |
| DSP | 1 / 87 | pengali |
| RAM / PLL | 0 / 0 | |
| Fmax | 161,13 MHz | slow 1100mV 85C |
| Setup / hold slack | 13,79 / 0,37 ns | lolos |

## 2. ASIC (LibreLane, Sky130A)
| Parameter | Nilai | Keterangan |
|---|---|---|
| Ukuran die | 150 x 150 um (0,0225 mm2) | ditetapkan di config.json |
| Luas core | 17.759,5 um2 | |
| Luas standard cell | 3.955 um2 | |
| Utilisasi | 22,3% | |
| Pin sinyal | 20 (+2 daya) | motor_core, tanpa LED/HEX |
| Panjang kabel | 7.594 um | setelah routing |

## 3. Isi chip ASIC (579 sel)
| Jenis sel | Jumlah | Fungsi |
|---|---|---|
| Gerbang kombinasional | 180 | hitung dan keputusan |
| Tap cell | 245 | mencegah latch-up |
| Buffer timing | 77 | memperbaiki timing dan slew |
| Flip-flop | 42 | cnt, thr, timer, state, dll. |
| Inverter | 12 | membalik sinyal |
| Buffer clock | 23 | menyebarkan clock |

Ditambah 3.875 fill cell (pengisi ruang, tanpa fungsi logika).

## 4. Power
| Komponen | FPGA | ASIC |
|---|---|---|
| Total | 423,62 mW | 0,0096 mW |
| Statis | 411,25 mW | hampir nol |
| Dinamis (logika) | 0,73 mW | hampir seluruh total |
| I/O | 11,64 mW | tidak dipisah |

Power ASIC 9,6 uW diambil dari power.rpt sudut nom_tt (25 C, 1,8 V).
librelane/results/metrics.json mencatat 11,3 uW.
Power FPGA berstatus Low confidence (data toggle rate belum cukup).

## 5. Hasil pemeriksaan ASIC
| Cek | Hasil |
|---|---|
| DRC | 0 |
| LVS | 0 error |
| Antenna | 0 |
| Setup / hold slack | 392,66 / 0,108 ns |
| Max slew / cap | 0 / 0 |
| Max fanout | 1 (akar clock, dibiarkan) |

Layout: [layout.png](../librelane/results/layout.png)
