# FemtoRV32 SoC — Complete Architecture Reference

This document describes the complete hardware organization, memory map, data paths, and software view of the custom RISC-V SoC.

The goal is to understand:

* How the CPU sees the system
* How software reaches hardware
* How memory and peripherals are connected
* How the complete computer is assembled

---

# 1. Complete System Overview

```text
                         +----------------------+
                         |     RISC-V CPU       |
                         |     FemtoRV32        |
                         |                      |
                         |  RV32I Instructions  |
                         +----------+-----------+
                                    |
                                    |
                             CPU Memory Bus
                                    |
                                    |
                    +---------------+---------------+
                    |                               |
                    v                               v

              +-----------+                  +-------------+
              | Bus       |                  | Bus         |
              | Decoder   |                  | Multiplexer |
              +-----------+                  +-------------+

                    |
                    |
       +------------+------------+-------------+-------------+
       |            |            |             |             |
       v            v            v             v             v


    +-------+   +-------+   +-------+    +-------+    +-------+
    | BOOT  |   | SRAM  |   | GPIO  |    | UART  |    | TIMER |
    | ROM   |   |       |   |       |    |       |    |       |
    +-------+   +-------+   +-------+    +-------+    +-------+

       |            |            |             |             |
       |            |            |             |             |
       v            v            v             v             v

    Program      Variables     LEDs       Serial PC      Time
    Storage      Stack         Pins       Terminal       Delay
```

---

# 2. Complete Memory Map

The CPU has a **32-bit address space**.

Possible addresses:

```text
0x0000_0000
        |
        |
        |
0xFFFF_FFFF
```

Only a small part is currently used.

---

# 3. Address Space Layout

```text
+------------------------------------------------+
|                                                |
|                0xFFFF_FFFF                     |
|                                                |
|                                                |
|              Unused Space                      |
|                                                |
|                                                |
+------------------------------------------------+
|                                                |
|                                                |
|              Future Expansion                  |
|                                                |
|                                                |
+------------------------------------------------+
|                                                |
| 0x1000_0200                                    |
| +--------------------------------------------+ |
| |                                            | |
| | TIMER                                      | |
| |                                            | |
| +--------------------------------------------+ |
|                                                |
| 0x1000_0100                                    |
| +--------------------------------------------+ |
| |                                            | |
| | UART                                       | |
| |                                            | |
| +--------------------------------------------+ |
|                                                |
| 0x1000_0000                                    |
| +--------------------------------------------+ |
| |                                            | |
| | GPIO                                       | |
| |                                            | |
| +--------------------------------------------+ |
|                                                |
|                                                |
| 0x0002_0000                                    |
|                                                |
| +--------------------------------------------+ |
| |                                            | |
| | SRAM                                       | |
| | 64 KB                                      | |
| |                                            | |
| +--------------------------------------------+ |
|                                                |
| 0x0001_0000                                    |
|                                                |
|                                                |
| +--------------------------------------------+ |
| |                                            | |
| | BOOT ROM                                   | |
| | 64 KB                                      | |
| |                                            | |
| +--------------------------------------------+ |
|                                                |
| 0x0000_0000                                    |
+------------------------------------------------+
```

---

# 4. Detailed Memory Map Table

| Address Range               |  Size | Device   | Purpose              |
| --------------------------- | ----: | -------- | -------------------- |
| `0x0000_0000 - 0x0000_FFFF` | 64 KB | Boot ROM | Program storage      |
| `0x0001_0000 - 0x0001_FFFF` | 64 KB | SRAM     | Variables, stack     |
| `0x1000_0000 - 0x1000_00FF` | 256 B | GPIO     | Digital IO           |
| `0x1000_0100 - 0x1000_01FF` | 256 B | UART     | Serial communication |
| `0x1000_0200 - 0x1000_02FF` | 256 B | TIMER    | Hardware timing      |

---

# 5. CPU View of the World

The CPU does not know:

* ROM
* RAM
* UART
* GPIO

The CPU only knows:

```
Address
Data
Read
Write
```

Example:

```text
CPU instruction:

store value 1
to address 0x10000000


        CPU

         |
         |
         v

Address = 0x10000000
Data    = 1
Write   = yes


         |
         |
         v


Bus Decoder


         |
         |
         v


GPIO


         |
         |
         v


LED ON
```

---

# 6. Hardware Block Diagram

```text

                     CLOCK
                       |
                       |
                       v

                 +-----------+
RESET ---------->|           |
                 | FemtoRV32 |
                 |   CPU     |
                 |           |
                 +-----+-----+
                       |
                       |
                 Address/Data Bus
                       |
                       |
          +------------+-------------+
          |                          |
          v                          v


    +------------+             +-------------+
    | Address    |             | Read Data   |
    | Decoder    |             | Multiplexer |
    +------------+             +-------------+


          |
          |
          +-------------------------------+
          |               |               |
          v               v               v


      +-------+       +-------+       +--------+
      | ROM   |       | SRAM  |       | IO     |
      +-------+       +-------+       +--------+

                                          |
                         +----------------+---------------+
                         |                |               |
                         v                v               v


                      +------+        +------+       +-------+
                      | GPIO |        | UART |       | TIMER |
                      +------+        +------+       +-------+

```

---

# 7. CPU Bus Transaction Example

## Instruction Fetch

CPU wants instruction:

```
Address = PC
Read = 1
```

Example:

```
PC = 0x00000000
```

Flow:

```text
CPU

 |
 |
 v

Bus Decoder

 |
 |
 v

BOOT ROM


 |
 |
 v

Instruction returned


 |
 |
 v

CPU executes
```

---

# 8. GPIO Transaction Example

C code:

```c
GPIO_OUT = 1;
```

Compiler generates:

```
STORE instruction
```

CPU performs:

```
Address:
0x10000000

Data:
0x00000001

Write:
1
```

Hardware:

```text
CPU
 |
 |
 v
Bus
 |
 |
 v
GPIO Register
 |
 |
 v
Pin voltage changes
 |
 |
 v
LED ON
```

---

# 9. UART Transaction Example

C code:

```c
uart_putchar('A');
```

Software:

```
Write ASCII value:

'A' = 0x41
```

Hardware:

```text
CPU

 |
 |
 v

UART TX Register

 |
 |
 v

UART Serializer

 |
 |
 v

TX Pin

 |
 |
 v

Computer Terminal
```

---

# 10. Firmware Memory Layout

The software uses the hardware memory map.

```text

BOOT ROM
0x00000000

+-------------------------+
|                         |
| .text                   |
|                         |
| Program Instructions    |
|                         |
+-------------------------+

|                         |
| .rodata                 |
| Constants               |
|                         |
+-------------------------+



SRAM
0x00010000


+-------------------------+
|                         |
| .data                   |
| Initialized variables   |
|                         |
+-------------------------+

+-------------------------+
|                         |
| .bss                    |
| Zero initialized data   |
|                         |
+-------------------------+

+-------------------------+
|                         |
| Stack                   |
|                         |
| grows downward          |
|                         |
+-------------------------+

0x00020000

```

---

# 11. Boot Sequence Diagram

```text

POWER ON

   |
   |
   v

RESET ACTIVE

   |
   |
   v

CPU PC = 0x00000000

   |
   |
   v

Fetch instruction from ROM

   |
   |
   v

_start()

   |
   |
   +----------------+
   |                |
   v                v

Setup Stack     Initialize RAM


   |
   |
   v

Call main()


   |
   |
   +----------------------+
   |                      |
   v                      v


UART Output          GPIO Control


"Hello World"        LED Blink

```

---

# 12. Software to Hardware Relationship

```text
+------------------------------+
|          main.c              |
+------------------------------+

             |
             |
             v

+------------------------------+
|       Driver Headers         |
|                              |
| uart.h   gpio.h   timer.h   |
+------------------------------+

             |
             |
             v

+------------------------------+
|      Memory Addresses        |
+------------------------------+

             |
             |
             v

+------------------------------+
|      Hardware Registers      |
+------------------------------+

             |
             |
             v

+------------------------------+
|        RTL Modules           |
|                              |
| gpio.v uart.v timer.v        |
+------------------------------+

             |
             |
             v

+------------------------------+
|       FPGA Hardware          |
+------------------------------+

```

---

# 13. Complete Project Mental Model

When you press reset:

```text
             Human
              |
              |
              v

          C Program

              |
              v

        Compiler

              |
              v

     RISC-V Instructions

              |
              v

        FemtoRV32 CPU

              |
              v

        Memory Bus

              |
      +-------+-------+
      |       |       |
      v       v       v

    ROM     RAM     IO

                    |
          +---------+---------+
          |         |         |
          v         v         v

        GPIO      UART     TIMER

          |         |         |

          v         v         v

       LED       PC       Delay

```

---

This is the complete "map" of the SoC. It is the reference diagram to keep beside the RTL and firmware while learning or extending the design.
