The next milestone is to give the CPU a writable memory region and verify that `LW` and `SW` instructions work correctly. We'll keep the design simple: instruction fetches come from a Boot ROM, while data accesses (and optionally later instruction fetches) can target SRAM.

## Memory Map

We'll use a small, easy-to-decode layout:

```text
0x00000000 - 0x00003FFF   Boot ROM (16 KB)
0x00010000 - 0x00013FFF   SRAM (16 KB)
```

## 1. Address Decoder

Update `soc.v` to select between ROM and SRAM based on `mem_addr`.

```verilog
wire rom_sel = (mem_addr[31:14] == 18'h0000);      // 0x00000000-0x00003FFF
wire ram_sel = (mem_addr[31:14] == 18'h0004);      // 0x00010000-0x00013FFF

wire [31:0] rom_rdata;
wire [31:0] ram_rdata;

assign mem_rdata =
    rom_sel ? rom_rdata :
    ram_sel ? ram_rdata :
              32'h00000000;
```

Connect the SRAM:

```verilog
bootrom rom (
    .addr(mem_addr),
    .data(rom_rdata)
);

sram ram (
    .clk(clk),
    .addr(mem_addr),
    .wdata(mem_wdata),
    .wmask(mem_wmask),
    .rdata(ram_rdata),
    .enable(ram_sel)
);
```

---

# 2. SRAM Module

This RAM supports byte, halfword, and word writes through the CPU's `mem_wmask`.

```verilog
module sram
(
    input         clk,
    input         enable,
    input  [31:0] addr,
    input  [31:0] wdata,
    input  [3:0]  wmask,
    output [31:0] rdata
);

parameter WORDS = 4096;

reg [31:0] mem [0:WORDS-1];

wire [11:0] word_addr = addr[13:2];

assign rdata = enable ? mem[word_addr] : 32'h00000000;

always @(posedge clk)
begin
    if(enable) begin
        if(wmask[0]) mem[word_addr][7:0]   <= wdata[7:0];
        if(wmask[1]) mem[word_addr][15:8]  <= wdata[15:8];
        if(wmask[2]) mem[word_addr][23:16] <= wdata[23:16];
        if(wmask[3]) mem[word_addr][31:24] <= wdata[31:24];
    end
end

endmodule
```

This is a synchronous write, asynchronous read RAM, which works well for simulation and many FPGA synthesis flows.

---

# 3. Bare-Metal Test Program

We want to verify:

- `SW`
    
- `LW`
    
- ALU operations
    
- Memory addressing
    

```c
#define RAM ((volatile unsigned int *)0x00010000)

int main(void)
{
    RAM[0] = 0x12345678;
    RAM[1] = 0xCAFEBABE;

    unsigned int a = RAM[0];
    unsigned int b = RAM[1];

    RAM[2] = a + b;

    while(1)
    {
    }
}
```

If everything works:

```text
0x00010000 = 0x12345678
0x00010004 = 0xCAFEBABE
0x00010008 = 0xDE031136
```

(The sum wraps naturally as a 32-bit unsigned addition.)

---

# 4. Monitor Memory Transactions

In the testbench, print every read and write.

```verilog
always @(posedge clk)
begin
    if (dut.cpu.mem_wmask != 4'b0000)
        $display("WRITE %08x <= %08x mask=%b",
                 dut.cpu.mem_addr,
                 dut.cpu.mem_wdata,
                 dut.cpu.mem_wmask);

    if (dut.cpu.mem_rstrb)
        $display("READ  %08x -> %08x",
                 dut.cpu.mem_addr,
                 dut.cpu.mem_rdata);
end
```

Expected output will include writes similar to:

```text
WRITE 00010000 <= 12345678 mask=1111
WRITE 00010004 <= cafebabe mask=1111
WRITE 00010008 <= de031136 mask=1111
```

---

# 5. Verify RAM Contents

At the end of simulation, inspect the RAM directly.

```verilog
initial begin
    #500;

    $display("RAM[0] = %08x", dut.ram.mem[0]);
    $display("RAM[1] = %08x", dut.ram.mem[1]);
    $display("RAM[2] = %08x", dut.ram.mem[2]);

    $finish;
end
```

You should see:

```text
RAM[0] = 12345678
RAM[1] = cafebabe
RAM[2] = de031136
```

---

## A Note About the Memory Map

With the current map, the Boot ROM occupies `0x00000000` and SRAM starts at `0x00010000`. Code executes from ROM, while variables live in SRAM. To make a compiled C program work correctly, you'll also need:

- A linker script that places `.text` in ROM and `.data`/`.bss` in SRAM.
    
- Startup code (`crt0.S`) that copies initialized `.data` from ROM to SRAM and zeros `.bss` before calling `main()`.
    

That setup is the next logical step, allowing you to compile and run standard bare-metal C programs rather than hand-crafted test code. After that, you can add a GPIO peripheral and verify memory-mapped I/O using the same bus interface.
