# **Learning journey**: a textbook-style set of notes that explains:

- **Why each block exists**
    
- **What problem it solves**
    
- **Why it is designed that way**
    
- **What concepts are being introduced**
    
- **What mistakes beginners usually make**
    
- **How the hardware and software connect**
    
- **How a real embedded SoC is built from zero**
    

The document should teach someone who starts with:

> "I know almost nothing about CPUs, memory, buses, or SoCs. I want to understand how a chip can run C code."

That is a different document from the engineering reference.

I would restructure it as a **course/tutorial**, not just a project log.

---

# Course: Building a RISC-V Embedded SoC From Scratch

## Learning Goal

By the end, the student understands:

```text
C Program
    |
    v
Compiler
    |
    v
Machine Instructions
    |
    v
CPU Executes Instructions
    |
    v
Memory System
    |
    v
Bus
    |
    v
Peripherals
    |
    v
Physical Pins
```

The final achievement:

> Build a small computer system on an FPGA that boots, executes C code, prints text, and controls hardware.

---

# Module 0 — The Big Picture: What Are We Building?

## Lesson

Before building anything, understand the final machine.

A computer is made from five fundamental ideas:

```
              Computer

                  CPU
                   |
             +-----+-----+
             |           |
          Memory      Devices
             |           |
          Program     UART
          Data        GPIO
                      Timer
```

Every computer, from a microcontroller to a desktop CPU, follows this idea.

The difference is scale.

---

## Example: A Microcontroller

A normal microcontroller contains:

```
+--------------------------------+
|                                |
|            CPU                 |
|                                |
|    Flash       RAM             |
|                                |
|    GPIO        UART            |
|                                |
|    Timer       ADC             |
|                                |
+--------------------------------+
```

Everything is inside one chip.

This is a System-on-Chip.

---

## Lesson Learned

A SoC is not magic.

It is:

> CPU + memory + communication paths + hardware blocks

connected together.

---

# Module 1 — Understanding the CPU

## Question

What does a CPU actually do?

A CPU does one simple thing:

```
Fetch
 |
Decode
 |
Execute
 |
Repeat
```

Millions or billions of times.

---

## Example

A C program:

```c
x = x + 1;
```

does not exist inside the CPU.

The compiler transforms it:

```
C code

x=x+1

   |
   v

RISC-V instructions

load
add
store
```

The CPU only understands numbers:

```
001001001010101010
```

Those numbers are instructions.

---

## Lesson Learned

The CPU does not understand:

- C
    
- Python
    
- variables
    
- functions
    

The CPU understands:

- instructions
    
- registers
    
- memory addresses
    

---

# Module 2 — Why RISC-V?

## Before RISC-V

Many CPU architectures are closed:

- ARM
    
- x86
    

The instruction design is controlled by companies.

RISC-V changed this.

---

## RISC-V Idea

RISC-V is:

- open
    
- simple
    
- modular
    

A basic CPU can implement:

```
RV32I

32-bit
Integer instructions
```

Enough to run C.

---

## Lesson Learned

A CPU architecture is a contract.

The compiler says:

"I will generate these instructions."

The CPU says:

"I know how to execute these instructions."

---

# Module 3 — Selecting FemtoRV32

## Why not build CPU first?

A beginner mistake:

"I want to build a computer. I will start by making a CPU."

A CPU is already a huge project.

Instead:

Use a small educational CPU.

FemtoRV32 teaches:

- instruction decoding
    
- registers
    
- memory interface
    
- execution state machine
    

---

## CPU Interface

The CPU does not directly connect to RAM.

It asks:

```
Give me address X

Read data

or

Store data
```

Example:

```
CPU

address = 0x10000000

write = 1

data = 1
```

means:

"Write 1 to GPIO."

---

## Lesson Learned

A CPU should not know the details of devices.

The CPU only needs a memory interface.

---

# Module 4 — Memory

## Why does a CPU need memory?

The CPU needs:

1. Instructions
    
2. Data
    

Example:

Program:

```
Turn LED ON
```

stored in:

```
ROM
```

Variable:

```
counter = 5
```

stored in:

```
RAM
```

---

## ROM vs RAM

ROM:

```
Permanent

Program storage
```

RAM:

```
Temporary

Working area
```

---

## Lesson Learned

A computer is:

```
Instructions + Data
```

The CPU is useless without memory.

---

# Module 5 — Address Space

## The Important Idea

The CPU does not see devices.

It sees addresses.

Example:

```
Address

0x00000000

means ROM
```

```
0x10000000

means GPIO
```

---

This is called:

## Memory Mapping

A device becomes a memory location.

---

Example:

C code:

```c
GPIO = 1;
```

Hardware:

```
CPU writes address

0x10000000

Bus detects address

GPIO receives data

LED turns on
```

---

## Lesson Learned

Memory mapping is the bridge between software and hardware.

---

# Module 6 — The Bus

## Problem

The CPU needs to communicate with many things.

Without a bus:

```
CPU
 |
 +-- ROM
 |
 +-- RAM
 |
 +-- UART
 |
 +-- GPIO
```

The wiring becomes impossible.

---

A bus creates a standard highway:

```
             CPU

              |

             BUS

    +---------+---------+
    |         |         |

   ROM       RAM      UART
```

---

## Bus Decoder

The decoder asks:

"What address is this?"

Example:

```
Address:
0x10000100


Decoder:

UART owns this address
```

---

## Lesson Learned

The bus is the communication system of the computer.

---

# Module 7 — GPIO

## Why GPIO?

A computer needs to interact with the outside world.

GPIO means:

General Purpose Input Output.

Examples:

Output:

```
LED
Motor
Relay
```

Input:

```
Button
Sensor
Switch
```

---

## Software View

Hardware:

```
GPIO register
```

Software:

```c
GPIO_OUT = 1;
```

The CPU writes a number.

The pin changes voltage.

---

## Lesson Learned

Digital electronics becomes software-controlled through registers.

---

# Module 8 — UART

## Problem

How do we know the CPU is alive?

LED is limited.

We need communication.

UART gives:

```
CPU

  |
  |
serial wire

  |
Computer terminal
```

---

Example:

C:

```c
printf("Hello");
```

becomes:

```
CPU
 |
UART register
 |
TX pin
 |
USB converter
 |
PC terminal
```

---

## Lesson Learned

UART is the first debugging tool for embedded systems.

---

# Module 9 — Timer

## Problem

Software loops are unreliable.

Bad:

```c
for(i=0;i<100000;i++);
```

Why?

CPU speed changes.

---

Hardware timer:

```
clock
 |
counter
 |
software reads time
```

---

## Lesson Learned

Good embedded systems use hardware timing.

---

# Module 10 — Running C Code

## The Missing Link

Hardware alone cannot run C.

We need:

```
Compiler

Linker

Startup code
```

---

C program:

```
main()
```

is not the first thing executed.

The CPU starts at:

```
_start()
```

---

Startup does:

```
setup stack

initialize memory

call main()
```

---

## Lesson Learned

Every embedded program has a hidden beginning.

---

# Module 11 — Boot Process

When power turns on:

```
RESET

 |

CPU starts

 |

ROM address 0

 |

startup code

 |

main()

 |

application
```

---

This is the same idea used in:

- Arduino
    
- ESP32
    
- STM32
    
- Raspberry Pi boot process
    

---

# Module 12 — Simulation

Why simulate?

Because debugging hardware is expensive.

Simulation lets us ask:

"Does my computer work?"

before building the chip.

---

Test:

```
Reset

CPU fetches instruction

UART sends data

GPIO changes
```

---

# Module 13 — FPGA Implementation

FPGA is where the design becomes physical.

RTL:

```
Verilog
```

becomes:

```
Logic gates
```

becomes:

```
Hardware circuit
```

---

Flow:

```
Verilog

 |

Synthesis

 |

Place & Route

 |

Bitstream

 |

FPGA
```

---

# Final Understanding

After this journey:

A student should look at an embedded system and see:

```
              Application
                  |
                  |
               C code
                  |
                  |
             Compiler
                  |
                  |
          Machine Instructions
                  |
                  |
              CPU Core
                  |
                  |
              Bus System
                  |
        +---------+---------+
        |         |         |
      Memory    UART      GPIO
```

Not as a black box.

---

## How I suggest we continue

I would turn this into a **proper lesson notebook**, one chapter at a time:

```
Lesson 0  - What is a computer?
Lesson 1  - Digital logic foundation
Lesson 2  - How a CPU works
Lesson 3  - RISC-V architecture
Lesson 4  - Building the memory system
Lesson 5  - Designing the bus
Lesson 6  - Adding peripherals
Lesson 7  - Creating the SoC
Lesson 8  - Writing firmware
Lesson 9  - Boot process
Lesson 10 - FPGA implementation
Lesson 11 - Debugging techniques
Lesson 12 - Expanding into a real embedded platform
```

Each lesson would include:

- Concept
    
- Why it exists
    
- Simple example
    
- How it appears in our SoC
    
- Common beginner mistakes
    
- Practical exercise
    

This would become a personal **"Build Your Own RISC-V SoC" textbook**.
