This is the first real peripheral and demonstrates that the memory-mapped I/O architecture works. Since **FemtoRV32 already provides a memory bus**, the GPIO peripheral is simply another slave on that bus.

## GPIO Register Map

Keep the register interface simple and similar to many microcontrollers.

|Address|Register|Description|
|--:|---|---|
|`0x10000000`|`GPIO_OUT`|Output value|
|`0x10000004`|`GPIO_DIR`|Direction (`1=output`, `0=input`)|
|`0x10000008`|`GPIO_IN`|Current input state|

For a first implementation, `GPIO_IN` can simply reflect the external input pins.

---

## GPIO Peripheral

```verilog
module gpio
#(
    parameter WIDTH = 8
)
(
    input clk,

    input        cs,
    input        rd,
    input        wr,

    input [31:0] addr,
    input [31:0] wdata,
    input [3:0]  wmask,

    output reg [31:0] rdata,

    input  [WIDTH-1:0] gpio_in,
    output reg [WIDTH-1:0] gpio_out,
    output reg [WIDTH-1:0] gpio_dir
);

always @(posedge clk) begin

    if(cs && wr) begin

        case(addr[3:2])

        2'b00: begin
            if(wmask[0])
                gpio_out <= wdata[WIDTH-1:0];
        end

        2'b01: begin
            if(wmask[0])
                gpio_dir <= wdata[WIDTH-1:0];
        end

        endcase

    end

end

always @(*) begin

    rdata = 32'h00000000;

    case(addr[3:2])

    2'b00:
        rdata = gpio_out;

    2'b01:
        rdata = gpio_dir;

    2'b10:
        rdata = gpio_in;

    endcase

end

endmodule
```

---

# Address Decoder

Add GPIO to the SoC.

```verilog
wire gpio_sel =
    (mem_addr[31:8] == 24'h100000);
```

Instantiate it.

```verilog
wire [31:0] gpio_rdata;

gpio gpio0
(
    .clk(clk),

    .cs(gpio_sel),
    .rd(mem_rstrb),
    .wr(|mem_wmask),

    .addr(mem_addr),
    .wdata(mem_wdata),
    .wmask(mem_wmask),

    .rdata(gpio_rdata),

    .gpio_in(gpio_inputs),
    .gpio_out(gpio_outputs),
    .gpio_dir(gpio_direction)
);
```

Then include it in the read multiplexer.

```verilog
assign mem_rdata =
      rom_sel  ? rom_rdata  :
      ram_sel  ? ram_rdata  :
      gpio_sel ? gpio_rdata :
                 32'h00000000;
```

---

# Top-Level Pins

```verilog
module soc
(
    input clk,
    input reset,

    input  [7:0] gpio_in,
    output [7:0] gpio_out,
    output [7:0] gpio_dir
);
```

These pins can later connect directly to FPGA I/O.

---

# Bare-Metal Driver

```c
#define GPIO_OUT (*(volatile unsigned int *)0x10000000)
#define GPIO_DIR (*(volatile unsigned int *)0x10000004)
#define GPIO_IN  (*(volatile unsigned int *)0x10000008)
```

---

# LED Blink Example

```c
#define GPIO_OUT (*(volatile unsigned int *)0x10000000)
#define GPIO_DIR (*(volatile unsigned int *)0x10000004)

static void delay(void)
{
    volatile unsigned int i;

    for(i=0;i<100000;i++)
        ;
}

int main(void)
{
    GPIO_DIR = 0xff;

    while(1)
    {
        GPIO_OUT = 0x55;
        delay();

        GPIO_OUT = 0xaa;
        delay();
    }
}
```

If eight LEDs are attached:

```
01010101

10101010

01010101

10101010
```

---

# Even Simpler Test

If you don't want delays yet:

```c
int main(void)
{
    GPIO_DIR = 0xff;

    unsigned int value = 1;

    while(1)
    {
        GPIO_OUT = value;
        value <<= 1;

        if(value == 0)
            value = 1;
    }
}
```

The LEDs will appear to "run" across the outputs.

---

# Testbench Verification

Monitor GPIO changes:

```verilog
always @(posedge clk)
begin
    if (dut.gpio0.gpio_out != gpio_prev) begin
        $display("%0t GPIO=%02x",
                 $time,
                 dut.gpio0.gpio_out);

        gpio_prev <= dut.gpio0.gpio_out;
    end
end

reg [7:0] gpio_prev;
```

Expected output:

```
1500 GPIO=55
2850 GPIO=aa
4200 GPIO=55
5600 GPIO=aa
```

---

# FPGA Example

On a board with eight LEDs:

```verilog
assign LED = gpio_out;
```

Since `gpio_dir` is all ones in the example, the LEDs will blink in the alternating `0x55`/`0xAA` pattern.

---

## Recommended Enhancement: GPIO Output Register

A common refinement is to drive the external pins according to the direction register, rather than exposing `gpio_out` directly. For example:

```verilog
genvar i;
generate
    for (i = 0; i < WIDTH; i = i + 1) begin : gpio_buf
        assign gpio[i] = gpio_dir[i] ? gpio_out[i] : 1'bz;
    end
endgenerate
```

This allows each GPIO pin to act as either an input or an output, matching the behavior of typical microcontrollers. It also makes the GPIO block ready for real FPGA or ASIC implementations where bidirectional I/O is required.
