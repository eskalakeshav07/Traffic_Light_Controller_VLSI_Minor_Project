# Traffic Light Controller — VLSI Minor Project 01

**Subject:** VLSI Design  
**Project:** 01 — Traffic Light Controller (Timer and Sensor)  
**Source brief:** UNLOX Academy — `20684383-Minor_project_01_VLSI_July.pdf`

A two-road traffic-light controller implemented as Verilog Finite State Machines (FSMs), verified by simulation in **Icarus Verilog** and **EDA Playground**. This repository contains the complete RTL, testbenches, simulation waveforms, logs/VCD traces, and a live browser simulation for demonstration.

---

## Repository Contents

| File | Description |
|---|---|
| [`Traffic_Light_Timer.v`](Traffic_Light_Timer.v) | Part A RTL — timer-based 6-state FSM (`Traffic_Light_Time`) |
| [`Traffic_Light_Timer_tb.v`](Traffic_Light_Timer_tb.v) | Part A testbench |
| [`Traffic_Light_Sensor.v`](Traffic_Light_Sensor.v) | Part B RTL — sensor-based 4-state FSM (`Traffic_Light_Sensor`) |
| [`Traffic_Light_Sensor_tb.v`](Traffic_Light_Sensor_tb.v) | Part B testbench |
| [`wave_timer.png`](wave_timer.png) | Part A waveform generated from real Icarus Verilog VCD |
| [`wave_sensor.png`](wave_sensor.png) | Part B waveform generated from real Icarus Verilog VCD |
| [`simulation.html`](simulation.html) | Live interactive simulation (open in browser; no server needed) |
| [`sim/`](sim/) | Simulation scripts, VCD dumps, traces (`timer_trace.csv`, `sensor_trace.csv`), and logs |
| [`20684383-Minor_project_01_VLSI_July.pdf`](20684383-Minor_project_01_VLSI_July.pdf) | Original project brief |
| [`README_MINOR_PROJECT.md`](README_MINOR_PROJECT.md) | Detailed report skeleton, viva Q&A, and simulation steps |

> **Live demo:** open `simulation.html` in any browser → **Part A → Play** for the automatic timer cycle, or **Part B** and press the SNS1/SNS2 vehicle buttons to switch roads on demand. No installation required.

---

## Part A — Timer-Based Controller (`Traffic_Light_Time`)

Fixed-time control: a 4-bit `count` holds each state for `SEC5 = 15` or `SEC1 = 3` clock cycles before advancing.

**Sequence:** `S0 → S1 → S2 → S3 → S4 → S5 → S0`

| State | TL1 `lights[5:3]` | TL2 `lights[2:0]` | `lights[5:0]` | Delay |
|---|---|---|---|---|
| S0 | Red | Green | `100001` | 15 cycles |
| S1 | Red | Yellow | `100010` | 3 cycles |
| S2 | Red | Red | `100100` | 3 cycles |
| S3 | Green | Red | `001100` | 15 cycles |
| S4 | Yellow | Red | `010100` | 3 cycles |
| S5 | Red | Red | `100100` | 3 cycles |

Ports: `clk`, `clr` (asynchronous active-high reset → S0), `lights[5:0]`.

![Timer waveform](wave_timer.png)

*Figure: Icarus Verilog waveform — `state` cycles 0→1→2→3→4→5→0 and `lights` follows 100001→100010→100100→001100→010100→100100. S0/S3 are wide (15 cycles), all other states are short (3 cycles). The two all-red states (S2, S5) provide safety clearance.*

---

## Part B — Sensor-Based Controller (`Traffic_Light_Sensor`)

Demand-based control with no fixed timer: `SNS2=1` requests Road 2, `SNS1=1` requests Road 1. Implemented as a 3-process FSM (state register + next-state logic + output logic).

**Sequence:** `S0 → S1 → S2 → S3 → S0`

| State | TL1 | TL2 | Transition |
|---|---|---|---|
| S0 | Green (`00`) | Red (`10`) | → S1 if `SNS2`, else stay |
| S1 | Yellow (`01`) | Red (`10`) | → S2 |
| S2 | Red (`10`) | Green (`00`) | → S3 if `SNS1`, else stay |
| S3 | Red (`10`) | Yellow (`01`) | → S0 |

Encoding: `green = 2'b00, yellow = 2'b01, red = 2'b10`.  
Ports: `clk`, `clr`, `SNS1`, `SNS2`, `TL1[1:0]`, `TL2[1:0]`.

![Sensor waveform](wave_sensor.png)

*Figure: Icarus Verilog waveform — TL1=Green/TL2=Red initially; when SNS2 goes high the FSM passes through Yellow to TL2=Green; when SNS1 goes high it returns through Yellow to TL1=Green. Reproduces the brief's testbench stimulus (SNS sequence with #40/#30/#20 delays).*

---

## How to Simulate

### Option 1 — EDA Playground (no install)
1. Left pane (`testbench.sv`) = testbench file, right pane (`design.sv`) = design file (one part at a time).
2. Select **Icarus Verilog**, tick **Open EPWave after run**, click **Run**.
3. In EPWave: **Get Signals → Append All** → keep `lights/clk/clr/count/state` (Timer) or `SNS1/SNS2/TL1/TL2/clk/clr` (Sensor) → **Radix → Binary** → zoom fit.

### Option 2 — Local Icarus Verilog
```bash
iverilog -o timer_sim.vvp -s Traffic_Light_Time_tb Traffic_Light_Timer.v Traffic_Light_Timer_tb.v
vvp timer_sim.vvp

iverilog -o sensor_sim.vvp -s Traffic_Light_Sensor_tb Traffic_Light_Sensor.v Traffic_Light_Sensor_tb.v
vvp sensor_sim.vvp
```
Instrumented testbenches in `sim/` also emit VCD dumps (`timer_dump.vcd`, `sensor_dump.vcd`) and `$monitor` logs (`timer_log.txt`, `sensor_log.txt`); `sim/make_waves.ps1` renders the PNG waveforms above from those VCDs.

### Option 3 — Vivado / ModelSim
Add the design as a Design Source and the testbench as a Simulation Source, set the testbench as simulation top, then run behavioral simulation.

---

## Results Summary

- ✅ Both FSMs compile and simulate without errors in Icarus Verilog 12.0.
- ✅ Timer: full S0–S5 cycle repeats; `count` verifies SEC5=15 / SEC1=3 timing.
- ✅ Sensor: road switching occurs only on SNS1/SNS2 requests, always via Yellow; never Red→Green directly.
- ✅ Asynchronous reset `clr` returns both FSMs to S0 immediately.

## Comparison

| Aspect | Timer-Based | Sensor-Based |
|---|---|---|
| Switching decision | Fixed cycle count | Vehicle presence (SNS1/SNS2) |
| Green-time waste | High when road is empty | Low — on demand |
| Extra hardware | None | Road sensors |
| Best for | Predictable, balanced traffic | Variable / peak traffic |

## Limitations & Future Scope
- Delays are cycle counts for simulation visibility; real hardware scales them with a 1 Hz clock divider and a larger counter.
- Future work: four-way junction, pedestrian crossing state, emergency-vehicle priority, and FPGA synthesis (LUT/FF utilization, timing closure) in Vivado.

## Viva Notes
- **Why all-red states (S2/S5)?** Safety clearance so vehicles clear the junction before the other road turns green.
- **Why Yellow?** Warning interval; the light never goes Red→Green directly.
- **Async vs sync reset:** `posedge clr` in the sensitivity list makes reset asynchronous.
- **Both sensors high?** The waiting road is granted per the FSM: in S0, SNS2 forces S1; in S2, SNS1 forces S3.
