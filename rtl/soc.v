/**********************************************************************
 * soc.v
 *
 * FemtoRV32 based System-On-Chip
 *
 * Memory map:
 *
 * 0x0000_0000 - 0x0000_FFFF   Boot ROM
 * 0x0001_0000 - 0x0001_FFFF   SRAM
 *
 * 0x1000_0000 - 0x1000_00FF   GPIO
 * 0x1000_0100 - 0x1000_01FF   UART
 * 0x1000_0200 - 0x1000_02FF   TIMER
 *
 *********************************************************************/

`timescale 1ns / 1ps


module soc
#(
    parameter CLOCK_FREQ = 50_000_000,
    parameter BAUD_RATE  = 115200
)
(
    input wire clk,
    input wire reset,


    //--------------------------------------------------------------
    // External IO
    //--------------------------------------------------------------

    input  wire [7:0] gpio_in,

    output wire [7:0] gpio_out,

    output wire [7:0] gpio_dir,

    output wire uart_tx
);



    //--------------------------------------------------------------
    // CPU bus
    //--------------------------------------------------------------

    wire [31:0] mem_addr;

    wire [31:0] mem_wdata;

    wire [3:0]  mem_wmask;

    wire [31:0] mem_rdata;

    wire        mem_rstrb;

    wire        mem_rbusy;

    wire        mem_wbusy;



    //--------------------------------------------------------------
    // Chip selects
    //--------------------------------------------------------------

    wire rom_sel;

    wire ram_sel;

    wire gpio_sel;

    wire uart_sel;

    wire timer_sel;



    //--------------------------------------------------------------
    // Peripheral read buses
    //--------------------------------------------------------------

    wire [31:0] rom_rdata;

    wire [31:0] ram_rdata;

    wire [31:0] gpio_rdata;

    wire [31:0] uart_rdata;

    wire [31:0] timer_rdata;



    //--------------------------------------------------------------
    // CPU
    //--------------------------------------------------------------

    FemtoRV32
    #(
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

        .mem_rbusy(mem_rbusy),

        .mem_wbusy(mem_wbusy),

        .reset(reset)

    );



    //--------------------------------------------------------------
    // Address decoder
    //--------------------------------------------------------------

    bus_decoder decoder
    (
        .addr(mem_addr),

        .rom_sel(rom_sel),

        .ram_sel(ram_sel),

        .gpio_sel(gpio_sel),

        .uart_sel(uart_sel),

        .timer_sel(timer_sel),

        .invalid_sel()
    );



    //--------------------------------------------------------------
    // Read multiplexer
    //--------------------------------------------------------------

    bus_mux mux
    (
        .rom_sel(rom_sel),
        .ram_sel(ram_sel),
        .gpio_sel(gpio_sel),
        .uart_sel(uart_sel),
        .timer_sel(timer_sel),


        .rom_rdata(rom_rdata),
        .ram_rdata(ram_rdata),
        .gpio_rdata(gpio_rdata),
        .uart_rdata(uart_rdata),
        .timer_rdata(timer_rdata),


        .cpu_rdata(mem_rdata)
    );



    //--------------------------------------------------------------
    // Boot ROM
    //--------------------------------------------------------------

    bootrom rom
    (
        .clk(clk),

        .enable(rom_sel),

        .addr(mem_addr),

        .rdata(rom_rdata)
    );



    //--------------------------------------------------------------
    // SRAM
    //--------------------------------------------------------------

    sram ram
    (
        .clk(clk),

        .enable(ram_sel),

        .addr(mem_addr),

        .wdata(mem_wdata),

        .wmask(mem_wmask),

        .rdata(ram_rdata)
    );



    //--------------------------------------------------------------
    // GPIO
    //--------------------------------------------------------------

    gpio gpio0
    (
        .clk(clk),

        .reset(reset),

        .cs(gpio_sel),

        .rd(mem_rstrb),

        .wr(|mem_wmask),

        .addr(mem_addr),

        .wdata(mem_wdata),

        .wmask(mem_wmask),

        .rdata(gpio_rdata),


        .gpio_in(gpio_in),

        .gpio_out(gpio_out),

        .gpio_dir(gpio_dir)

    );



    //--------------------------------------------------------------
    // UART
    //--------------------------------------------------------------

    uart
    #(
        .CLOCK_FREQ(CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    )
    uart0
    (
        .clk(clk),

        .reset(reset),


        .cs(uart_sel),

        .rd(mem_rstrb),

        .wr(|mem_wmask),

        .addr(mem_addr),

        .wdata(mem_wdata),

        .wmask(mem_wmask),

        .rdata(uart_rdata),


        .tx(uart_tx)

    );



    //--------------------------------------------------------------
    // TIMER
    //--------------------------------------------------------------

    timer timer0
    (
        .clk(clk),

        .reset(reset),


        .cs(timer_sel),

        .rd(mem_rstrb),

        .wr(|mem_wmask),

        .addr(mem_addr),

        .wdata(mem_wdata),

        .wmask(mem_wmask),

        .rdata(timer_rdata),


        .irq()

    );



    //--------------------------------------------------------------
    // CPU never waits in this simple bus
    //--------------------------------------------------------------

    assign mem_rbusy = 1'b0;

    assign mem_wbusy = 1'b0;



endmodule
