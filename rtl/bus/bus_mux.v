/**********************************************************************
 * bus_mux.v
 *
 * Read-data multiplexer for the FemtoRV32 SoC.
 *
 * Selects one slave's read data and forwards it to the CPU.
 *
 * If no slave is selected, returns 0x00000000.
 *
 *********************************************************************/

`timescale 1ns / 1ps

module bus_mux
(
    input  wire        rom_sel,
    input  wire        ram_sel,
    input  wire        gpio_sel,
    input  wire        uart_sel,
    input  wire        timer_sel,

    input  wire [31:0] rom_rdata,
    input  wire [31:0] ram_rdata,
    input  wire [31:0] gpio_rdata,
    input  wire [31:0] uart_rdata,
    input  wire [31:0] timer_rdata,

    output reg  [31:0] cpu_rdata
);

always @(*) begin

    cpu_rdata = 32'h00000000;

    case (1'b1)

        rom_sel:
            cpu_rdata = rom_rdata;

        ram_sel:
            cpu_rdata = ram_rdata;

        gpio_sel:
            cpu_rdata = gpio_rdata;

        uart_sel:
            cpu_rdata = uart_rdata;

        timer_sel:
            cpu_rdata = timer_rdata;

        default:
            cpu_rdata = 32'h00000000;

    endcase

end

endmodule
