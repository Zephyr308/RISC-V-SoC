# FemtoRV32 Custom RISC-V SoC Development Documentation

## Document Structure

```text
FemtoRV32_SoC_Project_Documentation/

├── 00_Project_Overview.md
│
├── 01_Project_Goals_and_Architecture.md
│
├── 02_CPU_Core_Integration.md
│
├── 03_Bus_Architecture.md
│
├── 04_Memory_System.md
│
├── 05_Peripheral_Design.md
│   ├── GPIO
│   ├── UART
│   └── Timer
│
├── 06_System_On_Chip_Integration.md
│
├── 07_FPGA_Top_Level.md
│
├── 08_Bare_Metal_Firmware.md
│   ├── Linker
│   ├── Startup
│   ├── Drivers
│   └── Application
│
├── 09_Build_System.md
│
├── 10_Simulation_and_Verification.md
│
├── 11_FPGA_Bringup.md
│
└── 12_Future_Expansion.md
```

---

# 00 — Project Overview

## Project Name

**FemtoRV32 Minimal RISC-V System-on-Chip**

## Objective

Build a complete working RISC-V computer system from RTL:

- CPU core
    
- Memory system
    
- Bus fabric
    
- GPIO
    
- UART
    
- Timer
    
- Bare-metal software
    
- FPGA implementation flow
    

The final system should be capable of:

```text
Reset
 |
 v
Boot ROM
 |
 v
RISC-V CPU
 |
 v
Execute C program
 |
 +--> UART "Hello, world!"
 |
 +--> GPIO LED blink
 |
 +--> Timer delays
```

---

# 01 — Initial Architecture Decision

The CPU selected:

**FemtoRV32 Quark**

Characteristics:

|Feature|Value|
|---|---|
|ISA|RV32I|
|Registers|32 x 32-bit|
|Pipeline|Single-cycle FSM|
|Memory interface|Simple bus|
|Source|Single Verilog module|
|Target|FPGA friendly|

CPU interface:

```verilog
mem_addr
mem_wdata
mem_wmask
mem_rdata
mem_rstrb
mem_rbusy
mem_wbusy
```

Decision:

Keep CPU unchanged.

Create a surrounding SoC wrapper.

---

# 02 — CPU Integration

Directory:

```text
rtl/

cpu/
└── FemtoRV32.v
```

Responsibilities:

- Instruction fetch
    
- Decode
    
- Execute
    
- Register file
    
- Load/store operations
    

Reset:

```text
RESET_ADDR = 0x00000000
```

The CPU expects:

```text
address
 |
 v
memory/peripheral system
 |
 v
read data
```

---

# 03 — Bus Architecture

A reusable bus system was introduced.

Final structure:

```text
CPU
 |
 |
 +----------------+
 | bus decoder    |
 +----------------+
 |
 +---- ROM
 |
 +---- SRAM
 |
 +---- GPIO
 |
 +---- UART
 |
 +---- TIMER
```

Reason:

Avoid placing peripheral logic inside CPU.

Benefits:

- Easy expansion
    
- Cleaner RTL
    
- Independent testing
    
- FPGA portability
    

---

# 04 — Memory Map

The final address map:

```
0000_0000
 |
 | 64 KB
 |
 +----------------+
 | Boot ROM       |
 +----------------+
 |
0001_0000
 |
 | 64 KB
 |
 +----------------+
 | SRAM           |
 +----------------+


1000_0000

 +----------------+
 | GPIO           |
 +----------------+

1000_0100

 +----------------+
 | UART           |
 +----------------+

1000_0200

 +----------------+
 | TIMER          |
 +----------------+
```

---

# 05 — Peripherals

## GPIO

Purpose:

- LED output
    
- External pins
    
- Digital IO
    

Registers:

```
GPIO_BASE + 0x00

GPIO_OUT


GPIO_BASE + 0x04

GPIO_DIR


GPIO_BASE + 0x08

GPIO_IN
```

Software:

```c
gpio_set_direction(0xff);

gpio_write(1);
```

---

## UART

Purpose:

Console output.

Registers:

```
UART_BASE + 0x00

TXDATA


UART_BASE + 0x04

STATUS
```

Software:

```c
uart_puts(
"Hello, world!\n"
);
```

---

## Timer

Purpose:

Hardware timing.

Registers:

```
TIMER_BASE + 0x00

VALUE


TIMER_BASE + 0x04

COMPARE


TIMER_BASE + 0x08

CONTROL
```

Software:

```c
delay(500000);
```

---

# 06 — Complete RTL Organization

Final structure:

```text
rtl/

cpu/
└── FemtoRV32.v


bus/
├── bus_decoder.v
└── bus_mux.v


memory/
├── bootrom.v
└── sram.v


peripherals/
├── gpio.v
├── uart.v
├── uart_tx.v
└── timer.v


soc.v

top.v
```

---

# 07 — SoC Integration

`soc.v` connects:

```text
FemtoRV32

      |
      |
      BUS

      |
      +---- bootrom
      |
      +---- sram
      |
      +---- gpio
      |
      +---- uart
      |
      +---- timer
```

The CPU does not know peripherals exist.

---

# 08 — FPGA Wrapper

`top.v`

Responsibilities:

- Clock input
    
- Reset synchronizer
    
- GPIO tri-state
    
- UART pin
    

FPGA view:

```
FPGA pins

 |
 v

top.v

 |
 v

soc.v
```

---

# 09 — Bare Metal Software

Firmware tree:

```text
firmware/

start.S

linker.ld

uart.h

gpio.h

main.c

Makefile
```

---

# 10 — Boot Sequence

After reset:

```
PC = 0x00000000

        |
        v

_start()

        |
        v

initialize stack

        |
        v

copy .data

        |
        v

clear .bss

        |
        v

main()

        |
        +---- UART
        |
        +---- GPIO
        |
        +---- TIMER
```

---

# 11 — Linker Design

Memory:

```text
ROM

.text
.rodata


SRAM

.data
.bss
stack
```

The linker places:

```text
program code
        |
        v
Boot ROM
```

Variables:

```text
RAM
```

---

# 12 — Application Program

First test application:

Features:

- UART boot message
    
- SRAM verification
    
- LED blink
    

Output:

```
FemtoRV32 SoC boot
------------------
Hello, world!
SRAM test value:
0x12345678
Starting LED blink
```

---

# 13 — Build Flow

Command:

```bash
make
```

Produces:

```
firmware.elf

        |
        v

firmware.hex
```

Loaded into:

```
bootrom.v
```

---

# 14 — Simulation

Testbench:

```
sim/

tb_soc.v

uart_monitor.v
```

Checks:

## CPU

- Reset
    
- Fetch
    
- Execute
    

## Memory

- ROM reads
    
- SRAM writes
    

## Peripheral

- UART output
    
- GPIO activity
    

Expected:

```
Hello, world!
```

---

# 15 — Development Milestones Completed

|Stage|Status|
|---|---|
|Select CPU|Done|
|Integrate CPU|Done|
|Boot ROM|Done|
|SRAM|Done|
|Bus system|Done|
|GPIO|Done|
|UART TX|Done|
|Timer|Done|
|SoC wrapper|Done|
|FPGA wrapper|Done|
|Firmware startup|Done|
|C program|Done|
|Build system|Done|
|Simulation framework|Done|

---

# 16 — Future Expansion Roadmap

Possible next stages:

## Interrupt System

Add:

```
PLIC
CLINT
MTIME
```

---

## Better UART

Add:

- RX
    
- FIFO
    
- Interrupts
    

---

## More CPU Features

Upgrade:

```
RV32IM
RV32IMA
RV32IMAC
```

---

## DMA Controller

Allow:

```
Peripheral
    |
    v
Memory transfer
```

---

## Bootloader

Add:

```
ROM
 |
bootloader
 |
load application
```

---

## Operating System Support

Possible:

- FreeRTOS
    
- Zephyr
    
- RT-Thread
    

---

# Final Project Vision

The end goal is a complete educational and practical RISC-V SoC:

```
                 +----------------+
                 |   FemtoRV32    |
                 +-------+--------+
                         |
                    System Bus
                         |
       +---------+-------+-------+---------+
       |         |               |         |
      ROM       SRAM            IO       TIMER
       |         |               |
       |         |          +----+----+
       |         |          |         |
       |       Program     GPIO      UART
       |
       v

   Bare-metal C software

       |
       v

 "Hello world"
 LED blink
 Hardware control
```

---

This document is the engineering history of the build from the first CPU selection through a booting RISC-V SoC capable of running bare-metal C.
