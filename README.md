# Heart Rate Monitor using VHDL

CF225 – FPGA Project

A digital circuit that watches a heart-rate signal, raises an alarm on abnormal readings, and reports statistics after one minute of data. There is no real sensor: an LFSR-based generator imitates BPM readings.

## How it works

```
 clk, rst ─┬──────────────┬──────────────┐
           │              │              │
      ┌────▼───────┐  hr  │        ┌─────▼──────┐──► abnormal
      │hr_generator├──────┴───────►│ hr_monitor │──► done
      │ 16-bit LFSR│              │            │──► avg_hr / max_hr / min_hr / hrv
      └────────────┘              └────────────┘
```

| Block | File | What it does |
|-------|------|--------------|
| `hr_generator` | `src/hr_generator.vhd` | 16-bit LFSR (seed `x"ACE1"`, taps 15/13/12/10) advanced 16 steps per clock. The four 4-bit nibbles are summed (`s = 0..60`) and mapped to `HR = 42 + s*5/4` → 42…117 BPM, mean ≈ 80. |
| `hr_monitor` | `src/hr_monitor.vhd` | `abnormal` = 1 when HR < 60 or HR > 100 (combinational). Over `N_SAMPLES` (default 60) readings it computes average, max, min and HRV (average absolute difference between consecutive readings). `done` rises after the last sample. |
| testbench | `tb/tb_heart_rate_monitor.vhd` | Drives clock and reset, prints every reading (abnormal ones flagged), prints the final report and writes all readings to `heart_rate_data.csv`. |

One clock = one reading (treated as one second), so 60 readings = 1 minute.

## Expected results

Simulating 60 readings gives (see `results/simulation_output.txt`):

| Average | Max | Min | HRV | Abnormal readings | `done` rises at |
|--------:|----:|----:|----:|------------------:|----------------:|
| 79 BPM | 107 BPM | 57 BPM | 12 BPM | 6 | 605 ns |

## Run the simulation

### GHDL (free, cross-platform)

```bash
make          # compile + run, output in build/
make wave     # also writes build/wave.vcd for GTKWave
make clean
```

Or by hand:

```bash
ghdl -a --std=08 src/hr_generator.vhd src/hr_monitor.vhd tb/tb_heart_rate_monitor.vhd
ghdl -e --std=08 tb_heart_rate_monitor
ghdl -r --std=08 tb_heart_rate_monitor
```

### Xilinx ISE 14.7 / ISim

Add the three `.vhd` files to a project, set `tb_heart_rate_monitor` as the simulation top, and run the behavioral simulation. The same flow was used for synthesis (XST) and the RTL schematics shown in the slides.

## Repository layout

```
.
├── src/        design sources (hr_generator, hr_monitor)
├── tb/         testbench
├── docs/       project presentation (Heart_Rate_Monitor.pptx)
├── results/    sample simulation output and CSV
├── Makefile    GHDL build/run
└── README.md
```

## Future work

- Real pulse-sensor input
- Random-walk readings instead of independent samples
- Show results on a 7-segment display

## Team

- Gana Saleh Mohamed Elawady
- Magda Hitham Mohamed
- Abrar Ibrahem Abdelrahman
- Habiba Kamal Ahmed
