# QPSK Modem for DVB-S Systems

A complete hardware implementation of a QPSK (Quadrature Phase Shift Keying) modem targeting DVB-S (Digital Video Broadcasting – Satellite) systems, built from RTL all the way through a full ASIC design flow.

> Designed as a graduation project at Benha University, Faculty of Engineering — Electronics & Communications Department.

---

## What This Project Is

Most QPSK implementations you'll find online stop at simulation. This one doesn't.

The system was designed at RTL level in Verilog, prototyped on FPGA, and then taken through a complete ASIC flow — synthesis, static timing analysis, formal verification, DFT insertion, and place & route. The target use case is long-distance satellite communication, with a practical application in medical drone communication systems.

---

## Features

**Transmitter**
- Gray-coded QPSK constellation mapping (LUT-based)
- Up-sampling (×8)
- Root Raised Cosine (RRC) pulse shaping filter
- FSM-controlled data flow

**Receiver**
- Matched filter (RRC) for ISI reduction
- Automatic Gain Control (AGC) using statistical normalization
- Symbol Timing Recovery (Mueller & Müller algorithm)
- Carrier Recovery (PLL-based)
- Adaptive Equalizer (LMS + Decision Feedback Equalizer)
- QPSK Demodulator

**ASIC Flow**
- RTL → Gate-level netlist (Synthesis)
- Static Timing Analysis (STA) — setup and hold closure
- Formal Verification (equivalence checking)
- Design for Testability (DFT) — scan chain insertion
- Place & Route (Physical Design) — GDS generation

---

## System Architecture

```
TX Chain
─────────────────────────────────────────────────────
Bit Input → QPSK Mapping → Up-sample (×8) → RRC Filter → Output

RX Chain
─────────────────────────────────────────────────────
Input → Matched Filter → AGC → Symbol Timing Recovery
      → Carrier Recovery (PLL) → Equalizer → Demodulator → Bits
```

Each QPSK symbol carries 2 bits, mapped with Gray coding to minimize bit error rate at symbol boundaries.

---

## ASIC Design Flow

```
1. RTL Design          Verilog HDL — all blocks designed from scratch
2. Synthesis           Gate-level netlist generation, area/timing optimization
3. STA                 Setup and hold violation analysis and fix
4. Formal Verification Equivalence checking between RTL and netlist
5. DFT                 Scan chain insertion for testability
6. Place & Route       Floorplanning, CTS, routing, timing closure, GDS
```

---

## Tools & Technologies

| Category | Tools |
|---|---|
| HDL | Verilog |
| FPGA | Xilinx Vivado |
| Synthesis | Synopsys Design Compiler |
| Formal Verification | Synopsys Formality |
| Physical Design | Cadence / Synopsys IC Compiler |
| Simulation | ModelSim / VCS |

---

## Running the RTL Simulation

```bash
# Using VCS
vcs *.v -o simv
./simv

# Using ModelSim
vlog *.v
vsim -c tb_top -do "run -all"
```

---

## FPGA Implementation

1. Open the project in Xilinx Vivado
2. Run synthesis and implementation
3. Generate bitstream
4. Program your FPGA board

---

## Results

- Full TX/RX chain functionally verified through simulation
- Timing closure achieved post place-and-route
- DFT scan coverage validated
- Stable demodulation demonstrated under simulated channel impairments

---

## What's Next

- [ ] Add FEC (Reed-Solomon / LDPC)
- [ ] Extend to higher-order modulation (16-QAM, 64-QAM)
- [ ] Integrate with real RF front-end
- [ ] Frequency Hopping Spread Spectrum (FHSS) — already in progress

---

## Author

**Eslam Ashraf**
Electronics & Communications Engineering — Benha University

Interests: FPGA & Digital IC Design · ASIC & VLSI · Communication Systems

[![GitHub](https://img.shields.io/badge/GitHub-eslamaoao-181717?style=flat&logo=github)](https://github.com/eslamaoao)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Eslam%20Ashraf-0A66C2?style=flat&logo=linkedin)](https://linkedin.com/in/eslam-ashraf-b23692229)
