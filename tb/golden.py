# Golden model (kunci jawaban) motor_core, ditulis dari spesifikasi.
# Hasilnya vectors.txt: input dan output yang diharapkan untuk tiap clock.

PERIOD, RAMP_TICKS, DEAD_TICKS = 100, 4, 10   # 2 MHz: 1% = 1 clock

state, timer, duty, arah = "IDLE", 0, 0, 0
cnt, thr = 0, 0
transisi = set()
baris = []


def clock(rst_n, run, dir_req, speed):
    """Hitung keadaan setelah satu clock."""
    global state, timer, duty, arah, cnt, thr
    if not rst_n:
        state, timer, duty, arah, cnt, thr = "IDLE", 0, 0, 0, 0, 0
        return

    # PWM: duty diambil di akhir periode, 1% = 1 clock
    if cnt == PERIOD - 1:
        cnt, thr = 0, min(duty, 100)
    else:
        cnt += 1

    # Pengatur motor
    target = min(speed, 100)
    harus_rem = (not run) or (dir_req != arah)
    lama = state

    if state == "IDLE":
        timer = 0
        if run and target != 0:
            state = "DEADTIME" if dir_req != arah else "RAMP"
    elif state == "RAMP":
        if harus_rem:
            state, timer = "BRAKE", 0
        elif duty == target:
            state, timer = "RUN", 0
        elif timer == RAMP_TICKS - 1:
            timer = 0
            duty += 1 if duty < target else -1
        else:
            timer += 1
    elif state == "RUN":
        if harus_rem:
            state = "BRAKE"
        elif duty != target:
            state = "RAMP"
    elif state == "BRAKE":
        if not harus_rem:
            state, timer = "RAMP", 0
        elif duty == 0:
            timer = 0
            state = "DEADTIME" if dir_req != arah else "IDLE"
        elif timer == RAMP_TICKS - 1:
            timer = 0
            duty -= 1
        else:
            timer += 1
    elif state == "DEADTIME":
        if timer == DEAD_TICKS - 1:
            arah, state, timer = dir_req, "IDLE", 0
        else:
            timer += 1

    if state != lama:
        transisi.add((lama, state))


def jalankan(n, rst_n, run, dir_req, speed):
    """Tahan input yang sama selama n clock."""
    kode = ["IDLE", "RAMP", "RUN", "BRAKE", "DEADTIME"]
    for _ in range(n):
        clock(rst_n, run, dir_req, speed)
        pwm = int(cnt < thr)
        baris.append(f"{rst_n} {run} {dir_req} {speed} {pwm} {arah} {duty} {kode.index(state)}")


# Skenario          clock rst run dir speed
jalankan(               5, 0,  0,  0,  0)     # reset
jalankan(            6000, 1,  1,  0,  40)    # start
jalankan(            6000, 1,  1,  0,  80)    # tambah kecepatan
jalankan(            6000, 1,  1,  0,  20)    # kurangi
jalankan(            6000, 1,  1,  0,  127)   # lebih dari 100
jalankan(            6000, 1,  1,  1,  60)    # ganti arah saat jalan
jalankan(            3000, 1,  0,  1,  60)    # stop
jalankan(              50, 1,  1,  1,  90)    # start lagi
jalankan(              20, 1,  0,  1,  90)    # stop saat masih RAMP
jalankan(             600, 1,  1,  1,  90)    # batal stop saat BRAKE
jalankan(            1000, 1,  0,  1,  90)    # stop penuh
jalankan(            1000, 1,  1,  0,  30)    # start dengan arah beda
jalankan(               5, 0,  1,  0,  30)    # reset di tengah jalan
jalankan(            3000, 1,  1,  0,  30)

with open("vectors.txt", "w") as f:
    f.write("\n".join(baris) + "\n")

print(f"{len(baris)} clock ditulis, {len(transisi)} dari 10 transisi FSM dilewati")
