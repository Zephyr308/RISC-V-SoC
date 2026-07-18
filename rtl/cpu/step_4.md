This is the point where the SoC becomes genuinely useful. Once the UART works, you'll have a console for debugging, logging, and interacting with bare-metal software.

I also recommend one architectural improvement before adding the UART:

> **Replace the simple peripheral decoder with a reusable bus decoder.**

That way, adding timers, SPI, I²C, PWM, or other peripherals later only requires connecting another bus slave.

---

# Updated Memory Map

```text
0x00000000 - 0x00003FFF   Boot ROM
0x00010000 - 0x00013FFF   SRAM

0x10000000               GPIO_OUT
0x10000004               GPIO_DIR
0x10000008               GPIO_IN

0x10000100               UART_TXDATA
0x10000104               UART_STATUS
```

---

# UART Registers

Keep it minimal.

| Address    | Register | Description              |
| ---------- | -------- | ------------------------ |
| 0x10000100 | TXDATA   | Write one byte           |
| 0x10000104 | STATUS   | bit0 = transmitter ready |

Nothing more is required to print text.

---

# UART Transmitter

Instead of the earlier simplified UART, implement a proper UART with a baud-rate generator.

```verilog
module uart_tx
#(
    parameter CLOCK_FREQ = 50000000,
    parameter BAUD = 115200
)
(
    input clk,
    input reset,

    input wr,
    input [7:0] data,

    output tx,
    output busy
);
```

Internally it should contain:

* baud-rate divider
* idle state
* start bit
* 8 data bits (LSB first)
* stop bit

The state machine is:

```
IDLE
 ↓
START
 ↓
BIT0
 ↓
BIT1
 ↓
...
 ↓
BIT7
 ↓
STOP
 ↓
IDLE
```

This is a standard 8-N-1 UART compatible with USB serial adapters.

---

# UART Peripheral

Wrap the transmitter inside a memory-mapped peripheral.

```
UART Peripheral

                CPU
                 │
         mem_wdata[7:0]
                 │
        +--------▼---------+
        | UART Registers   |
        +--------┬---------+
                 │
          start transmit
                 │
        +--------▼---------+
        | UART TX Engine   |
        +--------┬---------+
                 │
                 TX
```

Registers:

```
TXDATA

write:
    starts transmit

STATUS

bit0 = ready
```

Read logic:

```
STATUS = !busy
```

---

# SoC Decoder

Add

```verilog
wire uart_sel =
    mem_addr[31:8] == 24'h100001;
```

Then

```verilog
assign mem_rdata =
      rom_sel  ? rom_rdata  :
      ram_sel  ? ram_rdata  :
      gpio_sel ? gpio_rdata :
      uart_sel ? uart_rdata :
                 32'h00000000;
```

---

# C Driver

```c
#define UART_DATA   (*(volatile unsigned int *)0x10000100)
#define UART_STATUS (*(volatile unsigned int *)0x10000104)
```

Transmit one character

```c
void uart_putchar(char c)
{
    while(!(UART_STATUS & 1))
        ;

    UART_DATA = c;
}
```

Print a string

```c
void uart_puts(const char *s)
{
    while(*s)
        uart_putchar(*s++);
}
```

---

# Main Program

```c
#define GPIO_OUT (*(volatile unsigned int *)0x10000000)
#define GPIO_DIR (*(volatile unsigned int *)0x10000004)

int main(void)
{
    GPIO_DIR = 0xff;

    uart_puts("Hello, world!\n");

    while(1)
    {
        GPIO_OUT ^= 0xff;
    }
}
```

When connected to a USB-to-UART adapter at **115200 baud, 8 data bits, no parity, 1 stop bit (115200 8-N-1)**, the serial terminal should display:

```
Hello, world!
```

---

# Testbench

A UART is easy to verify in simulation by sampling the `tx` line or by using a UART receiver model.

A simple monitor can capture transmitted bytes and print them as characters:

```
UART: H
UART: e
UART: l
UART: l
UART: o
UART: ,
UART:
UART: w
UART: o
UART: r
UART: l
UART: d
UART: !
UART:
```

or accumulate them into a string:

```
Hello, world!
```

This provides an automated regression test for the UART without requiring FPGA hardware.

---

# Recommended Project Structure

At this stage, it's worth reorganizing the design into reusable modules:

```text
rtl/
├── cpu/
│   └── FemtoRV32.v
│
├── bus/
│   ├── bus_decoder.v
│   └── bus_mux.v
│
├── memory/
│   ├── bootrom.v
│   └── sram.v
│
├── peripherals/
│   ├── gpio.v
│   ├── uart.v
│   ├── uart_tx.v
│   └── timer.v
│
├── soc.v
└── top.v
```

This separation keeps the CPU independent from the rest of the SoC and makes future additions straightforward.

## Suggested Next Milestone

After UART is working, the next feature should be a **machine timer peripheral (`mtime`/`mtimecmp`-style)**. That enables accurate delays without software busy loops and lays the groundwork for timer interrupts if you later switch to a FemtoRV32 variant that supports the RISC-V interrupt architecture. A timer is typically the last core peripheral needed before expanding into SPI flash, external memory, or a more sophisticated bus architecture.
