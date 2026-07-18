/**********************************************************************
 * bootrom.v
 *
 * Read-only boot memory for FemtoRV32 SoC.
 *
 * Address range example:
 *
 *   0x0000_0000 - 0x0000_FFFF
 *
 * Contents are loaded from firmware.hex.
 *
 * CPU accesses are byte addressed.
 * Memory array is word addressed.
 *
 *********************************************************************/

`timescale 1ns / 1ps

module bootrom
#(
    parameter ADDR_WIDTH = 16,      // Address space size
    parameter DATA_WIDTH = 32,

    parameter INIT_FILE = "firmware.hex"
)
(
    input  wire                  clk,

    input  wire                  enable,
    input  wire [31:0]           addr,

    output reg  [DATA_WIDTH-1:0] rdata
);


    //------------------------------------------------------------------
    // Number of words in ROM
    //
    // ADDR_WIDTH = 16:
    //
    // 64KB address space
    // 65536 bytes / 4 = 16384 words
    //
    //------------------------------------------------------------------

    localparam WORD_ADDR_WIDTH = ADDR_WIDTH - 2;

    localparam ROM_WORDS =
        (1 << WORD_ADDR_WIDTH);


    //------------------------------------------------------------------
    // ROM storage
    //------------------------------------------------------------------

    reg [DATA_WIDTH-1:0] rom [0:ROM_WORDS-1];


    //------------------------------------------------------------------
    // Firmware initialization
    //------------------------------------------------------------------

    initial begin

        $readmemh(
            INIT_FILE,
            rom
        );

    end


    //------------------------------------------------------------------
    // Read logic
    //
    // FemtoRV32 provides byte addresses.
    // Instructions are 32-bit aligned.
    //
    // addr[1:0] are ignored.
    //
    //------------------------------------------------------------------

    always @(*) begin

        if(enable)

            rdata = rom[addr[WORD_ADDR_WIDTH+1:2]];

        else

            rdata = {DATA_WIDTH{1'b0}};

    end


endmodule
