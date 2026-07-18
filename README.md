

# FemtoRV32 Custom RISC-V SoC

A complete educational RISC-V System-on-Chip (SoC) built from scratch using Verilog RTL and bare-metal C firmware.

The goal of this project is to understand how a real embedded computer system is constructed:

    C Program
        |
        v
    Compiler
        |
        v
    RISC-V Machine Code
        |
        v
    CPU Core
        |
        v
    Memory Bus
        |
        +----------------+
        |                |
        v                v
    Memory        Peripherals
                      |
             +--------+--------+
             |        |        |
             v        v        v
           GPIO     UART     TIMER

The final system boots from ROM, executes a RISC-V program, communicates through UART, controls GPIO pins, and runs bare-metal C code without an operating system.

---

# Project Motivation

Modern microcontrollers hide the internal design of a computer system.

A typical MCU contains:

- CPU
- Flash memory
- RAM
- GPIO
- UART
- Timers
- Communication interfaces

This project recreates those concepts from the ground up.

The objective is not only to build a working SoC, but to understand:

- How CPUs execute instructions
- How memory works
- How hardware and software communicate
- How peripherals become programmable
- How embedded firmware starts after reset

---

# Features

## CPU

- FemtoRV32 RISC-V processor
- RV32I instruction set
- 32-bit architecture
- Simple memory interface
- FPGA-friendly design

---

## Memory System

### Boot ROM

Stores:

- Reset vector
- Startup code
- Application program

### SRAM

Stores:

- Global variables
- Stack
- Runtime data

---

## Peripherals

### GPIO

Features:

- Digital input/output
- LED control
- External pin interface


### UART

Features:

- Serial transmitter
- 8-bit data
- Configurable baud rate

Used for:

    Hello, world!

debug output.


### TIMER

Features:

- Free-running counter
- Software delay support
- Time measurement

---

# Architecture Overview

    +----------------+
    |    FemtoRV32   |
    |      CPU       |
    +-------+--------+
            |
            |
         CPU BUS
            |
            |
    +-------+--------+
    | Bus Decoder    |
    +----------------+

            |
            |
    +-------+-------+-------+-------+
    |       |       |       |       |
    v       v       v       v       v

  ROM     SRAM    GPIO    UART   TIMER


---

# Memory Map

The CPU uses a unified 32-bit address space.

    0x0000_0000
    |
    |-------------------------------|
    |                               |
    |           Boot ROM            |
    |             64 KB             |
    |                               |
    |-------------------------------|
    |
    0x0001_0000
    |
    |-------------------------------|
    |                               |
    |            SRAM               |
    |             64 KB             |
    |                               |
    |-------------------------------|
    |
    0x1000_0000
    |
    |-------------------------------|
    |             GPIO              |
    |-------------------------------|
    |             UART              |
    |-------------------------------|
    |            TIMER              |
    |-------------------------------|
    |
    0xFFFF_FFFF


---

# Detailed Address Map

| Address | Size | Peripheral | Description |
|---------|------|------------|-------------|
| `0x00000000` | 64KB | Boot ROM | Program storage |
| `0x00010000` | 64KB | SRAM | Runtime memory |
| `0x10000000` | 256B | GPIO | Digital I/O |
| `0x10000100` | 256B | UART | Serial communication |
| `0x10000200` | 256B | TIMER | Hardware timer |

---

# Repository Structure

    FemtoRV32-SoC/

    ├── rtl/
    │
    │   ├── cpu/
    │   │   └── FemtoRV32.v
    │   │
    │   ├── bus/
    │   │   ├── bus_decoder.v
    │   │   └── bus_mux.v
    │   │
    │   ├── memory/
    │   │   ├── bootrom.v
    │   │   └── sram.v
    │   │
    │   ├── peripherals/
    │   │   ├── gpio.v
    │   │   ├── uart.v
    │   │   ├── uart_tx.v
    │   │   └── timer.v
    │   │
    │   ├── soc.v
    │   └── top.v
    │
    ├── firmware/
    │
    │   ├── start.S
    │   ├── linker.ld
    │   ├── uart.h
    │   ├── gpio.h
    │   ├── main.c
    │   └── Makefile
    │
    ├── sim/
    │
    │   ├── tb_soc.v
    │   └── uart_monitor.v
    │
    ├── docs/
    │
    │   ├── architecture.md
    │   ├── memory_map.md
    │   └── lessons.md
    │
    └── README.md
---

# Boot Process

When power is applied:

    RESET
     |
     v
    CPU starts
     |
     v
    PC = 0x00000000
     |
     v
    Fetch instruction from Boot ROM
     |
     v
    Execute startup code
     |
     v
    Initialize stack
     |
     v
    Initialize memory
     |
     v
    Call main()
     |
     v
    Run application


---

# Firmware Flow

    main.c

       |
       v

    Driver Layer

    uart.h
    gpio.h

       |
       v

    Memory mapped registers

       |
       v

    RTL Hardware

    uart.v
    gpio.v
    timer.v


---

# Example Application

The included firmware performs:

- UART startup message
- SRAM test
- GPIO LED blinking
- Timer delay


UART output:

    ## FemtoRV32 SoC boot

    Hello, world!
    SRAM test value: 0x12345678
    Starting LED blink


---

# Building Firmware

Requirements:

Install RISC-V GCC toolchain:

    riscv32-unknown-elf-gcc


Build:

    cd firmware
    make


Output:

    firmware.elf
    firmware.hex


The generated hex file is loaded into the boot ROM.


---

# Simulation

The simulation verifies:

- CPU reset
- Instruction fetch
- ROM access
- SRAM operation
- UART output
- GPIO activity


Example:

    iverilog \
    -g2012 \
    -o sim.out \
    rtl/**/*.v \
    sim/tb_soc.v

    vvp sim.out


Expected:

    FemtoRV32 SoC boot
    ------------------
    Hello, world!


---

# Learning Path

This project was built in stages:


## Stage 1 — CPU

Understand:

- Instruction execution
- Registers
- Program counter
- Memory interface


## Stage 2 — Memory

Learn:

- ROM
- RAM
- Address spaces


## Stage 3 — Bus

Learn:

- Address decoding
- Hardware communication


## Stage 4 — Peripherals

Build:

- GPIO
- UART
- Timer


## Stage 5 — Firmware

Learn:

- Startup code
- Linker scripts
- Bare-metal C


## Stage 6 — Integration

Combine:

- Hardware
- Software
- FPGA


---

# Design Philosophy

This project follows several principles:


## 1. CPU Independence

The CPU should not know about peripherals.

The bus handles communication.


## 2. Memory Mapped Hardware

Devices are controlled through addresses.

Example:

    GPIO_OUT = 1;


becomes:

    CPU writes address 0x10000000


---

## 3. Simple First

The design intentionally avoids:

- Operating systems
- Complex buses
- Cache
- MMU


The focus is understanding the fundamentals.


---

# Future Improvements

Possible extensions:


## CPU

- RV32IM
- Multiply/divide support
- Compressed instructions


## Interrupt System

Add:

- Timer interrupts
- UART interrupts
- External interrupts


## Communication

Add:

- UART RX
- SPI
- I2C


## Memory

Add:

- External RAM
- Flash controller
- DMA


## Software

Support:

- FreeRTOS
- Zephyr RTOS
- Bootloader
---

# Learning Outcome

After completing this project, you should understand how a modern embedded system is built:

    Hardware Description Language
                |
                v
            FPGA Logic
                |
                v
            CPU + Memory
                |
                v
            Peripherals
                |
                v
            Firmware
                |
                v
        Embedded Application


This repository represents the complete journey from digital logic concepts to a working RISC-V embedded computer.


---

# License

Open-source educational project.

Feel free to study, modify, and extend the design.
