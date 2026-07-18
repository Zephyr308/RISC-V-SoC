Before adding RAM or peripherals, the CPU should repeatedly fetch instructions from a boot ROM. The goal is to verify the instruction fetch state machine, program counter, and reset logic.

## Step 1: Top-Level SoC

Create a minimal `soc.v` that contains only:

- FemtoRV32
    
- Boot ROM
    
- Constant wait-state signals
    

```verilog
module soc
(
    input clk,
    input reset
);

wire [31:0] mem_addr;
wire [31:0] mem_rdata;
wire [31:0] mem_wdata;
wire [3:0]  mem_wmask;
wire        mem_rstrb;

FemtoRV32 #(
    .RESET_ADDR(32'h00000000)
)
cpu
(
    .clk(clk),

    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_wmask(mem_wmask),
    .mem_rdata(mem_rdata),
    .mem_rstrb(mem_rstrb),

    .mem_rbusy(1'b0),
    .mem_wbusy(1'b0),

    .reset(reset)
);

bootrom rom
(
    .addr(mem_addr),
    .data(mem_rdata)
);

endmodule
```

Notice that:

- `mem_rbusy` is always zero because the ROM responds immediately.
    
- `mem_wbusy` is always zero because there is nothing to write yet.
    

---

# Step 2: Boot ROM

The CPU addresses memory by byte address.

The ROM stores 32-bit words.

```verilog
module bootrom
(
    input  [31:0] addr,
    output [31:0] data
);

parameter WORDS = 1024;

reg [31:0] rom [0:WORDS-1];

initial begin
    $readmemh("firmware.hex", rom);
end

assign data = rom[addr[11:2]];

endmodule
```

Notice the indexing:

```
addr[11:2]
```

because

```
0x00000000 -> word 0
0x00000004 -> word 1
0x00000008 -> word 2
```

The two least significant address bits are ignored because RISC-V instructions are word-aligned in this design.

---

# Step 3: First ROM Contents

Initially, don't even use a compiler.

Just create

```
firmware.hex
```

with

```
00000013
00000013
00000013
00000013
00000013
00000013
```

Each instruction

```
0x00000013
```

is

```
ADDI x0,x0,0
```

which is the RISC-V NOP.

---

# Expected Execution

After reset:

```
PC = 0x00000000

fetch

NOP

PC = 0x00000004

fetch

NOP

PC = 0x00000008

fetch

NOP
```

The processor should simply walk through ROM forever.

---

# Step 4: Testbench

```verilog
`timescale 1ns/1ps

module tb;

reg clk = 0;
reg reset = 0;

soc dut
(
    .clk(clk),
    .reset(reset)
);

always #5 clk = ~clk;

initial
begin

    $dumpfile("soc.vcd");
    $dumpvars(0,tb);

    reset = 0;

    repeat(4)
        @(posedge clk);

    reset = 1;

    repeat(30)
        @(posedge clk);

    $finish;
end

endmodule
```

---

# Step 5: Watch the Program Counter

For simulation, temporarily expose the CPU's program counter. One simple approach is to add a debug output to the CPU:

```verilog
output [31:0] debug_pc;

assign debug_pc = PC;
```

Then monitor it in the testbench:

```verilog
always @(posedge clk)
begin
    $display("%08x", dut.cpu.debug_pc);
end
```

You should see:

```
00000000
00000004
00000008
0000000c
00000010
00000014
...
```

This confirms that the CPU is fetching sequential instructions from the ROM.

---

# Step 6: Verify Memory Bus Activity

You can also monitor the instruction fetch bus:

```verilog
always @(posedge clk)
begin
    if (dut.cpu.mem_rstrb)
        $display("FETCH addr=%08x instr=%08x",
                 dut.cpu.mem_addr,
                 dut.cpu.mem_rdata);
end
```

Expected output:

```
FETCH addr=00000000 instr=00000013
FETCH addr=00000004 instr=00000013
FETCH addr=00000008 instr=00000013
FETCH addr=0000000c instr=00000013
```

---

## Success Criteria

At the end of this stage, you should be able to verify that:

- The CPU comes out of reset and starts at `RESET_ADDR` (`0x00000000`).
    
- `mem_addr` increments by 4 bytes for each instruction fetch.
    
- `mem_rstrb` is asserted during instruction fetches.
    
- The boot ROM returns the correct 32-bit instruction from `firmware.hex`.
    
- The CPU executes the NOPs without stalling or accessing data memory.
    

Once this is working, the next step is to add SRAM and a simple address decoder so that load/store instructions can access RAM while instruction fetches continue to come from the boot ROM.
