# riscv_cpu

# RISC-V Pipelined CPU with Data Cache (Verilog)

A fully functional **5-stage pipelined RISC-V CPU** designed and implemented in Verilog, with an integrated **data cache**, hazard handling, and simulation support.

This project focuses on building a realistic processor pipeline and solving practical issues like **data hazards, memory latency, and unknown (X) propagation**.

---

##  Architecture Overview

The processor follows a classic **5-stage pipeline**:

1. **IF (Instruction Fetch)**
2. **ID (Instruction Decode)**
3. **EX (Execute)**
4. **MEM (Memory Access)**
5. **WB (Write Back)**

Each stage is separated using pipeline registers to ensure proper instruction flow.

---

## Features

###  Core CPU

* 5-stage pipelined architecture
* Custom **ALU** (ADD, SUB, AND, OR, XOR, SLT)
* **Control Unit** for instruction decoding
* **Immediate Generator** (I, S, B types)
* Register file with synchronous write

### Pipeline Handling

* IF/ID, ID/EX, EX/MEM, MEM/WB registers
* Reset-safe pipeline (no X propagation)
* Basic hazard handling (stall support)

### Memory System

* Instruction memory (ROM-style)
* Data memory (RAM-style)

### Data Cache

* Direct-mapped cache (16 lines)
* Tag + valid bit implementation
* Cache hit/miss detection
* Stall generation during miss
* Write-through behavior

### Simulation

* Tested using:

  * Icarus Verilog (`iverilog`)
  * GTKWave (`gtkwave`)
* Waveforms verified for:

  * Correct pipeline flow
  * Cache stall behavior
  * Register writeback correctness

---

## Project Structure

```
│   .gitignore
│   dump.vcd
│   README.md
│
├───docs
│   │   architecture.md
│   │   block_diagram.png
│   │
│   └───waveforms
├───programs
│   │   program.hex
│   │
│   └───test_programs
├───rtl
│       alu.v
│       alu_control.v
│       branch_predictor.v
│       control_unit.v
│       data_cache.v
│       data_memory.v
│       forwarding_unit.v
│       immediate_generator.v
│       instruction_memory.v
│       mux.v
│       pc.v
│       register_file.v
│       stall_unit.v
│       top_module.v
│
├───scripts
│       compile.sh
│       simulate.sh
│
├───sim
│       run.sh
│       tb_alu.vvp
│       tb_alu_ctrl.vvp
│       tb_control.vvp
│       tb_imem.vvp
│       tb_pc.vvp
│       tb_rf.vvp
│       tb_top.vvp
│
└───tb
        tb_alu.v
        tb_alu_control.v
        tb_control_unit.v
        tb_instruction_memory.v
        tb_pc.v
        tb_register_file.v
        tb_top.v

```

---

## How to Run

### 1. Compile

```
iverilog -o sim/tb_top.vvp tb/tb_top.v rtl/*.v
```

### 2. Simulate

```
vvp sim/tb_top.vvp
```

### 3. View Waveforms

```
gtkwave dump.vcd
```

---

##  Example Waveform Insights

* Stable PC increment (`pc_current → pc_next`)
* Correct instruction propagation across pipeline stages
* Cache stall behavior during misses
* Register writeback functioning correctly

---

## Key Challenges Solved

* Eliminated **X propagation issues** using proper reset + defaults
* Ensured **correct pipeline synchronization** across all stages
* Designed **cache stall mechanism** without corrupting pipeline
* Fixed **write-back path for both ALU and memory instructions**

---

## Future Improvements

* Forwarding unit (data hazard resolution)
* Branch prediction (2-bit / BTB)
* Instruction cache
* Performance counters (CPI, miss rate)
* Support for more RISC-V instructions

---

## Learning Outcomes

* Deep understanding of **CPU pipeline design**
* Hands-on experience with **RTL debugging**
* Practical insight into **memory hierarchy and caching**
* Real-world challenges in **hardware design and verification**

---

## Connect

If you're working on CPU design, RTL, or VLSI — feel free to connect or collaborate!

---
