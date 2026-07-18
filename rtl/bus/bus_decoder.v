/**********************************************************************
 * bus_decoder.v
 *
 * Simple memory map decoder for the FemtoRV32 SoC.
 *
 * Address Map
 * --------------------------------------------------------------------
 * 0x0000_0000 - 0x0000_FFFF   Boot ROM
 * 0x0001_0000 - 0x0001_FFFF   SRAM
 *
 * 0x1000_0000 - 0x1000_00FF   GPIO
 * 0x1000_0100 - 0x1000_01FF   UART
 * 0x1000_0200 - 0x1000_02FF   TIMER
 *
 * All outputs are combinational chip-selects.
 *
 *********************************************************************/

`timescale 1ns / 1ps

module bus_decoder
#(
    parameter ROM_BASE   = 32'h0000_0000,
    parameter ROM_SIZE   = 32'h0001_0000,   // 64 KB

    parameter RAM_BASE   = 32'h0001_0000,
    parameter RAM_SIZE   = 32'h0001_0000,   // 64 KB

    parameter GPIO_BASE  = 32'h1000_0000,
    parameter UART_BASE  = 32'h1000_0100,
    parameter TIMER_BASE = 32'h1000_0200,

    parameter MMIO_SIZE  = 32'h0000_0100    // 256 bytes per peripheral
)
(
    input  wire [31:0] addr,

    output wire rom_sel,
    output wire ram_sel,
    output wire gpio_sel,
    output wire uart_sel,
    output wire timer_sel,
    output wire invalid_sel
);

    //------------------------------------------------------------------
    // ROM
    //------------------------------------------------------------------

    assign rom_sel =
        (addr >= ROM_BASE) &&
        (addr < (ROM_BASE + ROM_SIZE));

    //------------------------------------------------------------------
    // SRAM
    //------------------------------------------------------------------

    assign ram_sel =
        (addr >= RAM_BASE) &&
        (addr < (RAM_BASE + RAM_SIZE));

    //------------------------------------------------------------------
    // GPIO
    //------------------------------------------------------------------

    assign gpio_sel =
        (addr >= GPIO_BASE) &&
        (addr < (GPIO_BASE + MMIO_SIZE));

    //------------------------------------------------------------------
    // UART
    //------------------------------------------------------------------

    assign uart_sel =
        (addr >= UART_BASE) &&
        (addr < (UART_BASE + MMIO_SIZE));

    //------------------------------------------------------------------
    // TIMER
    //------------------------------------------------------------------

    assign timer_sel =
        (addr >= TIMER_BASE) &&
        (addr < (TIMER_BASE + MMIO_SIZE));

    //------------------------------------------------------------------
    // Invalid Address
    //------------------------------------------------------------------

    assign invalid_sel =
        ~( rom_sel
         | ram_sel
         | gpio_sel
         | uart_sel
         | timer_sel );

endmodule
