**FemtoRV32 Quark** is small, readable, and already exposes a simple memory interface, making it an ideal CPU for a custom SoC.

I would not modify `cpu.v` very much. Instead, build everything around its memory bus. That keeps the CPU independent and lets peripherals be added without touching the processor.

## Proposed SoC

```
                 +----------------------+
                 |      FemtoRV32       |
                 |                      |
                 | mem_addr             |
                 | mem_rdata            |
                 | mem_wdata            |
                 | mem_wmask            |
                 | mem_rstrb            |
                 +----------+-----------+
                            |
                     32-bit Memory Bus
                            |
      +---------------------+----------------------+
      |                     |                      |
      |                     |                      |
+-----+------+      +-------+-------+      +-------+------+
| Boot ROM   |      | SRAM          |      | Peripheral   |
| 16-64 KB   |      | 64-256 KB     |      | Decoder      |
+------------+      +---------------+      +------+-------+
                                                  |
                        +------------+------------+-----------+
                        |            |            |           |
                     GPIO         UART TX      Timer      Future SPI
```

---

# Memory Map

```
0x00000000  Boot ROM
0x00010000  SRAM

0x10000000  GPIO OUT
0x10000004  GPIO DIR
0x10000008  GPIO IN

0x10000100  UART DATA
0x10000104  UART STATUS

0x10000200  TIMER VALUE
0x10000204  TIMER CONTROL
```

The CPU already generates

```
mem_addr
mem_wdata
mem_wmask
mem_rstrb
```

which is all the SoC needs.

---

# Top-Level Bus

A very small decoder is sufficient.

```verilog
wire rom_sel  = mem_addr < 32'h00010000;
wire ram_sel  = mem_addr >= 32'h00010000 &&
                mem_addr < 32'h00080000;

wire gpio_sel = mem_addr[31:8] == 24'h100000;
wire uart_sel = mem_addr[31:8] == 24'h100001;
wire timer_sel= mem_addr[31:8] == 24'h100002;
```

Then multiplex

```verilog
assign mem_rdata =
      rom_sel   ? rom_rdata :
      ram_sel   ? ram_rdata :
      gpio_sel  ? gpio_rdata :
      uart_sel  ? uart_rdata :
      timer_sel ? timer_rdata :
                  32'h00000000;
```

---

# ROM

A synchronous ROM initialized from a firmware image.

```verilog
reg [31:0] rom[0:16383];

initial
    $readmemh("firmware.hex",rom);

assign rom_rdata = rom[mem_addr[15:2]];
```

No wait states are required.

---

# SRAM

A simple block RAM.

```verilog
reg [31:0] ram[0:16383];

always @(posedge clk)
begin
    if(mem_wmask[0]) ram[word][7:0]   <= mem_wdata[7:0];
    if(mem_wmask[1]) ram[word][15:8]  <= mem_wdata[15:8];
    if(mem_wmask[2]) ram[word][23:16] <= mem_wdata[23:16];
    if(mem_wmask[3]) ram[word][31:24] <= mem_wdata[31:24];
end
```

---

# GPIO Peripheral

Registers

```
0x10000000 OUTPUT
0x10000004 DIRECTION
0x10000008 INPUT
```

The C code becomes

```c
#define GPIO_OUT (*(volatile uint32_t*)0x10000000)
#define GPIO_DIR (*(volatile uint32_t*)0x10000004)

GPIO_DIR = 0xff;
GPIO_OUT = 0x55;
```

---

# UART

Registers

```
DATA      0x10000100
STATUS    0x10000104

STATUS bit0 = TX Ready
```

The bare-metal driver is simply

```c
#define UART_DATA   (*(volatile uint32_t*)0x10000100)
#define UART_STATUS (*(volatile uint32_t*)0x10000104)

void putchar(char c)
{
    while(!(UART_STATUS & 1));

    UART_DATA = c;
}
```

---

# Timer

Useful for delays and eventually interrupts.

```
VALUE
COMPARE
CONTROL
```

Initially it can simply be a free-running 32-bit counter.

---

# Interrupt Controller (Future)

Although FemtoRV32 Quark does not implement machine interrupts, you could later migrate to a larger FemtoRV32 variant or another RV32I core that supports them. Designing the peripheral address space with an interrupt controller region reserved now makes future expansion easier.

```
0x10000300 IRQ_ENABLE
0x10000304 IRQ_PENDING
0x10000308 IRQ_ACK
```

---

# Directory Layout

```
rtl/
    FemtoRV32.v
    soc.v
    bus.v

memory/
    bootrom.v
    sram.v

peripherals/
    gpio.v
    uart_tx.v
    uart.v
    timer.v

firmware/
    crt0.S
    linker.ld
    main.c

sim/
    tb_soc.v

Makefile
```

---

## Development Roadmap

I would build the SoC in this order to keep each step testable:

1. Integrate `FemtoRV32` with a boot ROM and verify it fetches instructions.
    
2. Add SRAM and confirm read/write operations with a simple program.
    
3. Implement GPIO and run a C program that blinks an LED or toggles output bits.
    
4. Add the UART transmitter and print `"Hello, world!\n"` from bare-metal C.
    
5. Add a timer peripheral for delays.
    
6. Add optional peripherals (SPI flash, I²C, PWM, etc.) and eventually migrate to a bus standard like Wishbone if the design grows.
    

This approach keeps the CPU unchanged and treats it as a reusable processing element, with the SoC built as a clean collection of memory-mapped peripherals.
